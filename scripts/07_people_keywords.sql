-- People layer: job descriptions, performance reviews and AI keyword extraction
-- Run after 06_people_data.sql. Text is generated from each employee's real skill/certification data
-- (no names), then AI_COMPLETE extracts keywords mapped to SKILL / CERTIFICATION / RESPONSIBILITY.
USE WAREHOUSE RETAIL_BON_WH;
USE SCHEMA RETAIL_BON.PEOPLE;

-- ---------- JOB_DESCRIPTION ----------
INSERT OVERWRITE INTO JOB_DESCRIPTION
WITH role_resp AS (
  SELECT column1 ROLE_ID, column2 RESPONSIBILITY_ID FROM (VALUES
   (101,15),(101,25),(102,15),(102,25),(103,14),(103,20),(104,15),(104,16),(104,18),
   (105,17),(105,25),(106,17),(106,19),(107,17),(108,19),
   (109,12),(109,25),(110,12),(110,20),(111,20),(111,14),(112,20),
   (113,23),(113,25),(114,23),(115,22),(116,23),
   (117,24),(117,25),(118,24),(119,21),(120,24),
   (201,12),(201,25),(202,11),(202,25),(203,1),(203,3),(204,2),(204,4),(205,5),(205,6),
   (206,8),(206,9),(206,10),(207,7),(208,13))
), resp AS (
  SELECT x.ROLE_ID, LISTAGG(LOWER(rp.RESPONSIBILITY_NAME), ', ') WITHIN GROUP (ORDER BY rp.RESPONSIBILITY_ID) RESP
  FROM role_resp x JOIN RESPONSIBILITY rp ON rp.RESPONSIBILITY_ID = x.RESPONSIBILITY_ID GROUP BY 1
), sk AS (
  SELECT q.ROLE_ID, LISTAGG(LOWER(s.SKILL_NAME), ', ') WITHIN GROUP (ORDER BY s.SKILL_ID) SKILLS
  FROM ROLE_SKILL_REQUIREMENT q JOIN SKILL s ON s.SKILL_ID = q.SKILL_ID GROUP BY 1
), ce AS (
  SELECT q.ROLE_ID, LISTAGG(c.CERTIFICATION_NAME, ', ') WITHIN GROUP (ORDER BY c.CERTIFICATION_ID) CERTS
  FROM ROLE_CERTIFICATION_REQUIREMENT q JOIN CERTIFICATION c ON c.CERTIFICATION_ID = q.CERTIFICATION_ID GROUP BY 1
), r AS (
  SELECT ro.ROLE_ID, ro.ROLE_NAME, ro.ROLE_FAMILY, ro.FUNCTION, resp.RESP, sk.SKILLS, ce.CERTS
  FROM ROLE ro LEFT JOIN resp ON resp.ROLE_ID = ro.ROLE_ID LEFT JOIN sk ON sk.ROLE_ID = ro.ROLE_ID LEFT JOIN ce ON ce.ROLE_ID = ro.ROLE_ID
)
SELECT ROLE_ID, ROLE_ID,
  'The ' || ROLE_NAME || ' is part of the ' || ROLE_FAMILY || ' team within ' || FUNCTION || '. '
  || 'Key responsibilities: ' || COALESCE(RESP, 'support team objectives') || '. '
  || 'The role requires demonstrated ' || COALESCE(SKILLS, 'general business skills') || '. '
  || IFF(CERTS IS NULL, 'No certification is required for this role. ', 'Required certifications: ' || CERTS || '. ')
  || 'The employee works closely with peers and leadership to meet service-level and quality targets.'
FROM r;

-- ---------- PERFORMANCE_REVIEW (two periods per employee) ----------
INSERT OVERWRITE INTO PERFORMANCE_REVIEW
WITH periods AS (SELECT column1 P, column2 K FROM VALUES ('2025-H2',1),('2026-H1',2)),
skills AS (
  SELECT es.EMPLOYEE_ID, s.SKILL_NAME, es.PROFICIENCY, rs.MIN_PROFICIENCY
  FROM EMPLOYEE_SKILL es JOIN SKILL s ON s.SKILL_ID = es.SKILL_ID
  JOIN EMPLOYEE e ON e.EMPLOYEE_ID = es.EMPLOYEE_ID
  LEFT JOIN ROLE_SKILL_REQUIREMENT rs ON rs.ROLE_ID = e.ROLE_ID AND rs.SKILL_ID = es.SKILL_ID
), strengths AS (
  SELECT EMPLOYEE_ID, ARRAY_AGG(LOWER(SKILL_NAME)) WITHIN GROUP (ORDER BY PROFICIENCY DESC, SKILL_NAME) A
  FROM skills WHERE PROFICIENCY >= 4 GROUP BY 1
), gaps AS (
  SELECT EMPLOYEE_ID, ARRAY_AGG(LOWER(SKILL_NAME)) WITHIN GROUP (ORDER BY PROFICIENCY, SKILL_NAME) A
  FROM skills WHERE MIN_PROFICIENCY IS NOT NULL AND PROFICIENCY < MIN_PROFICIENCY GROUP BY 1
), missing_cert AS (
  SELECT e.EMPLOYEE_ID, ARRAY_AGG(c.CERTIFICATION_NAME) WITHIN GROUP (ORDER BY c.CERTIFICATION_ID) A
  FROM EMPLOYEE e JOIN ROLE_CERTIFICATION_REQUIREMENT rc ON rc.ROLE_ID = e.ROLE_ID AND rc.IS_MANDATORY
  JOIN CERTIFICATION c ON c.CERTIFICATION_ID = rc.CERTIFICATION_ID
  LEFT JOIN EMPLOYEE_CERTIFICATION ec ON ec.EMPLOYEE_ID = e.EMPLOYEE_ID AND ec.CERTIFICATION_ID = rc.CERTIFICATION_ID AND ec.STATUS = 'ACTIVE'
  WHERE ec.EMPLOYEE_ID IS NULL GROUP BY 1
), base AS (
  SELECT e.EMPLOYEE_ID, e.MANAGER_EMPLOYEE_ID, p.P, p.K,
         COALESCE(s.A, ARRAY_CONSTRUCT()) SA, COALESCE(g.A, ARRAY_CONSTRUCT()) GA, COALESCE(m.A, ARRAY_CONSTRUCT()) MA,
         MOD(ABS(HASH(e.EMPLOYEE_ID, p.K, 'v')), 4) V
  FROM EMPLOYEE e CROSS JOIN periods p
  LEFT JOIN strengths s ON s.EMPLOYEE_ID = e.EMPLOYEE_ID
  LEFT JOIN gaps g ON g.EMPLOYEE_ID = e.EMPLOYEE_ID
  LEFT JOIN missing_cert m ON m.EMPLOYEE_ID = e.EMPLOYEE_ID
  WHERE e.HIRE_DATE < IFF(p.K = 1, '2025-12-31'::DATE, '2026-06-30'::DATE)
)
SELECT ROW_NUMBER() OVER (ORDER BY EMPLOYEE_ID, K), EMPLOYEE_ID, MANAGER_EMPLOYEE_ID, P,
  LEAST(5, GREATEST(1, 4 - LEAST(2, ARRAY_SIZE(GA)) - IFF(ARRAY_SIZE(MA) > 0, 1, 0) + IFF(ARRAY_SIZE(SA) >= 2, 1, 0)
                        + IFF(V = 3, -1, 0) + IFF(V = 0 AND ARRAY_SIZE(GA) = 0, 1, 0))),
  'During ' || P || ', the associate '
  || IFF(ARRAY_SIZE(SA) = 0, 'met the basic expectations of the role',
       ARRAY_CONSTRUCT('consistently demonstrated strong ','was recognized by the team for reliable ','excelled at ','showed dependable ')[V]::STRING
       || SA[0]::STRING || IFF(ARRAY_SIZE(SA) > 1, ' and ' || SA[1]::STRING, ''))
  || '. '
  || IFF(ARRAY_SIZE(GA) = 0, '',
       ARRAY_CONSTRUCT('The associate needs to improve ','Several errors were traced to weak ','Further coaching is required on ','Performance fell below the role standard for ')[V]::STRING
       || GA[0]::STRING || IFF(ARRAY_SIZE(GA) > 1, ' and ' || GA[1]::STRING, '') || '. ')
  || IFF(ARRAY_SIZE(MA) = 0, '', 'The associate has not yet completed the ' || MA[0]::STRING || ', which is required for the role. ')
  || ARRAY_CONSTRUCT('The associate was punctual and dependable throughout the period.',
                     'The associate supported teammates during peak volume weeks.',
                     'The associate communicated clearly with the shift lead and the wider team.',
                     'Attendance was inconsistent, with several late arrivals.')[V]::STRING
FROM base;

-- ---------- Canonical vocabulary for keyword mapping ----------
CREATE OR REPLACE TABLE BEHAVIOR (BEHAVIOR_ID NUMBER PRIMARY KEY, BEHAVIOR_NAME STRING, MATCH_PATTERN STRING)
  COMMENT = 'Canonical workplace behaviors used to map review keywords';
INSERT INTO BEHAVIOR VALUES
 (1,'Attendance and Punctuality','attend|punctual|late|tardi|absen'),(2,'Communication','communicat'),
 (3,'Teamwork','team|teammate|collaborat|support'),(4,'Reliability','reliab|dependab|consisten'),
 (5,'Accuracy','error|accura|mistake|mislabel'),(6,'Peak Volume Performance','peak|volume|throughput'),
 (7,'Coachability','coach|improve|develop'),(8,'Meets Expectations','expectation|standard');

CREATE OR REPLACE TABLE VOCAB_TMP AS
  SELECT 'SKILL' ENTITY_TYPE, SKILL_ID ENTITY_ID, SKILL_NAME NAME FROM SKILL
  UNION ALL SELECT 'CERTIFICATION', CERTIFICATION_ID, CERTIFICATION_NAME FROM CERTIFICATION
  UNION ALL SELECT 'RESPONSIBILITY', RESPONSIBILITY_ID, RESPONSIBILITY_NAME FROM RESPONSIBILITY;

-- ---------- JOB_DESCRIPTION_KEYWORD (AI_COMPLETE structured output) ----------
INSERT OVERWRITE INTO JOB_DESCRIPTION_KEYWORD
WITH vl AS (SELECT LISTAGG(NAME, '; ') WITHIN GROUP (ORDER BY ENTITY_TYPE, ENTITY_ID) L FROM VOCAB_TMP),
x AS (
  SELECT j.JD_ID, AI_COMPLETE(
    model => 'llama3.3-70b',
    prompt => 'Extract the skills, responsibilities, tools and certifications from this job description. For each, give canonical_name as the exact matching name from this list, or an empty string if none matches: [' || vl.L || ']. Importance is HIGH for required items, MEDIUM otherwise. Job description: ' || j.DESCRIPTION_TEXT,
    model_parameters => {'temperature': 0},
    response_format => {'type':'json','schema':{'type':'object','properties':{'keywords':{'type':'array','items':{'type':'object','properties':{
       'keyword':{'type':'string'},'keyword_type':{'type':'string','enum':['SKILL','RESPONSIBILITY','TOOL','CERTIFICATION']},
       'importance':{'type':'string','enum':['HIGH','MEDIUM']},'canonical_name':{'type':'string'}},
       'required':['keyword','keyword_type','importance','canonical_name']}}},'required':['keywords']}}) R
  FROM JOB_DESCRIPTION j CROSS JOIN vl
), kw AS (
  SELECT x.JD_ID, f.value:keyword::STRING KEYWORD, f.value:keyword_type::STRING KT, f.value:importance::STRING IMP, TRIM(f.value:canonical_name::STRING) CN
  FROM x, LATERAL FLATTEN(input => x.R:keywords) f
)
SELECT kw.JD_ID, kw.KEYWORD, kw.KT, v.ENTITY_TYPE, v.ENTITY_ID, kw.IMP
FROM kw LEFT JOIN VOCAB_TMP v ON LOWER(v.NAME) = LOWER(kw.CN);

-- ---------- PERFORMANCE_REVIEW_KEYWORD (AI_COMPLETE structured output) ----------
INSERT OVERWRITE INTO PERFORMANCE_REVIEW_KEYWORD
WITH vl AS (SELECT LISTAGG(NAME, '; ') WITHIN GROUP (ORDER BY ENTITY_TYPE, ENTITY_ID) L FROM VOCAB_TMP),
x AS (
  SELECT r.REVIEW_ID, AI_COMPLETE(
    model => 'llama3.3-70b',
    prompt => 'Extract keywords from this performance review: strengths, gaps, skills and behaviors. For each, give canonical_name as the exact matching name from this list, or an empty string if none matches: [' || vl.L || ']. Review: ' || r.REVIEW_TEXT,
    model_parameters => {'temperature': 0},
    response_format => {'type':'json','schema':{'type':'object','properties':{'keywords':{'type':'array','items':{'type':'object','properties':{
       'keyword':{'type':'string'},'keyword_type':{'type':'string','enum':['STRENGTH','GAP','SKILL','BEHAVIOR']},
       'sentiment':{'type':'string','enum':['POSITIVE','NEGATIVE','NEUTRAL']},'canonical_name':{'type':'string'}},
       'required':['keyword','keyword_type','sentiment','canonical_name']}}},'required':['keywords']}}) R
  FROM PERFORMANCE_REVIEW r CROSS JOIN vl
), kw AS (
  SELECT x.REVIEW_ID, f.value:keyword::STRING KEYWORD, f.value:keyword_type::STRING KT, f.value:sentiment::STRING SN, TRIM(f.value:canonical_name::STRING) CN
  FROM x, LATERAL FLATTEN(input => x.R:keywords) f
)
SELECT kw.REVIEW_ID, kw.KEYWORD, kw.KT, kw.SN, v.ENTITY_TYPE, v.ENTITY_ID
FROM kw LEFT JOIN VOCAB_TMP v ON LOWER(v.NAME) = LOWER(kw.CN);

-- ---------- Fallback mapping 1: name containment / similarity ----------
UPDATE PERFORMANCE_REVIEW_KEYWORD k SET CANONICAL_ENTITY_TYPE = m.ENTITY_TYPE, CANONICAL_ENTITY_ID = m.ENTITY_ID
FROM (
  SELECT k2.KEYWORD, v.ENTITY_TYPE, v.ENTITY_ID
  FROM (SELECT DISTINCT KEYWORD FROM PERFORMANCE_REVIEW_KEYWORD WHERE CANONICAL_ENTITY_ID IS NULL) k2
  JOIN VOCAB_TMP v ON CONTAINS(LOWER(k2.KEYWORD), LOWER(v.NAME)) OR CONTAINS(LOWER(v.NAME), LOWER(k2.KEYWORD))
                   OR JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) >= 90
  QUALIFY ROW_NUMBER() OVER (PARTITION BY k2.KEYWORD ORDER BY JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) DESC, IFF(v.ENTITY_TYPE='SKILL',0,1)) = 1
) m
WHERE k.CANONICAL_ENTITY_ID IS NULL AND k.KEYWORD = m.KEYWORD;
UPDATE JOB_DESCRIPTION_KEYWORD k SET CANONICAL_ENTITY_TYPE = m.ENTITY_TYPE, CANONICAL_ENTITY_ID = m.ENTITY_ID
FROM (
  SELECT k2.KEYWORD, v.ENTITY_TYPE, v.ENTITY_ID
  FROM (SELECT DISTINCT KEYWORD FROM JOB_DESCRIPTION_KEYWORD WHERE CANONICAL_ENTITY_ID IS NULL) k2
  JOIN VOCAB_TMP v ON CONTAINS(LOWER(k2.KEYWORD), LOWER(v.NAME)) OR CONTAINS(LOWER(v.NAME), LOWER(k2.KEYWORD))
                   OR JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) >= 90
  QUALIFY ROW_NUMBER() OVER (PARTITION BY k2.KEYWORD ORDER BY JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) DESC, IFF(v.ENTITY_TYPE='SKILL',0,1)) = 1
) m
WHERE k.CANONICAL_ENTITY_ID IS NULL AND k.KEYWORD = m.KEYWORD;

-- ---------- Fallback mapping 2: behavior keywords ----------
UPDATE PERFORMANCE_REVIEW_KEYWORD k SET CANONICAL_ENTITY_TYPE = 'BEHAVIOR', CANONICAL_ENTITY_ID = m.BEHAVIOR_ID
FROM (
  SELECT k2.KEYWORD, b.BEHAVIOR_ID
  FROM (SELECT DISTINCT KEYWORD FROM PERFORMANCE_REVIEW_KEYWORD WHERE CANONICAL_ENTITY_ID IS NULL) k2
  JOIN BEHAVIOR b ON REGEXP_LIKE(LOWER(k2.KEYWORD), '.*(' || b.MATCH_PATTERN || ').*')
  QUALIFY ROW_NUMBER() OVER (PARTITION BY k2.KEYWORD ORDER BY b.BEHAVIOR_ID) = 1
) m
WHERE k.CANONICAL_ENTITY_ID IS NULL AND k.KEYWORD = m.KEYWORD;

-- ---------- Match-rate check ----------
SELECT 'JD' SRC, COUNT(*) KEYWORDS, ROUND(AVG(IFF(CANONICAL_ENTITY_ID IS NOT NULL,1,0))*100,1) PCT_MAPPED FROM JOB_DESCRIPTION_KEYWORD
UNION ALL
SELECT 'REVIEW', COUNT(*), ROUND(AVG(IFF(CANONICAL_ENTITY_ID IS NOT NULL,1,0))*100,1) FROM PERFORMANCE_REVIEW_KEYWORD;

DROP TABLE IF EXISTS VOCAB_TMP;
