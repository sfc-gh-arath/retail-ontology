-- Process layer: parse governance PDFs and extract keywords mapped to process, people and system entities.
-- Run after 11_process_docs.sql.
USE WAREHOUSE RETAIL_BON_WH;
USE SCHEMA RETAIL_BON.PROCESS;

-- ---------- Parse PDFs ----------
INSERT OVERWRITE INTO DOCUMENT_PARSED
SELECT d.DOC_ID, p.R:content::STRING, p.R:metadata:pageCount::NUMBER, CURRENT_TIMESTAMP()
FROM GOVERNANCE_DOCUMENT d,
LATERAL (SELECT AI_PARSE_DOCUMENT(TO_FILE('@RETAIL_BON.PROCESS.GOVERNANCE_DOCS', d.FILE_PATH), {'mode': 'LAYOUT'}) R) p;

-- ---------- Canonical vocabulary (process + people + systems) ----------
CREATE OR REPLACE TABLE VOCAB_TMP AS
SELECT 'PROCESS' ENTITY_TYPE, PROCESS_ID ENTITY_ID, PROCESS_NAME NAME FROM PROCESS
UNION ALL SELECT 'ACTIVITY', ACTIVITY_ID, ACTIVITY_NAME FROM ACTIVITY
UNION ALL SELECT 'PRECONDITION', PRECONDITION_ID, PRECONDITION_NAME FROM PRECONDITION
UNION ALL SELECT 'CONTROL', CONTROL_ID, CONTROL_NAME FROM CONTROL
UNION ALL SELECT 'FAILURE_MODE', FAILURE_MODE_ID, FAILURE_MODE_NAME FROM FAILURE_MODE
UNION ALL SELECT 'ROLE', ROLE_ID, ROLE_NAME FROM RETAIL_BON.PEOPLE.ROLE
UNION ALL SELECT 'CERTIFICATION', CERTIFICATION_ID, CERTIFICATION_NAME FROM RETAIL_BON.PEOPLE.CERTIFICATION
UNION ALL SELECT 'RESPONSIBILITY', RESPONSIBILITY_ID, RESPONSIBILITY_NAME FROM RETAIL_BON.PEOPLE.RESPONSIBILITY
UNION ALL SELECT 'SYSTEM', column1, column2 FROM VALUES (1,'E-COMMERCE'),(2,'WMS'),(3,'ERP'),(4,'PAYMENT GATEWAY');

-- ---------- Keyword extraction (AI_COMPLETE structured output) ----------
INSERT OVERWRITE INTO DOCUMENT_KEYWORD
WITH vl AS (SELECT LISTAGG(ENTITY_TYPE || ': ' || NAME, '; ') WITHIN GROUP (ORDER BY ENTITY_TYPE, ENTITY_ID) L FROM VOCAB_TMP),
x AS (
  SELECT p.DOC_ID, AI_COMPLETE(
    model => 'llama3.3-70b',
    prompt => 'You read retail governance documents (SOPs, policies, standards). Extract every process, activity (procedure step), precondition, control, failure mode, role, certification, responsibility and system mentioned. For each give keyword (as written), keyword_type, section_ref (the numbered section it appears in) and canonical_name = the exact name from this list that it refers to, or an empty string if none: [' || vl.L || ']. Document: ' || p.PARSED_TEXT,
    model_parameters => {'temperature': 0, 'max_tokens': 4096},
    response_format => {'type':'json','schema':{'type':'object','properties':{'keywords':{'type':'array','items':{'type':'object','properties':{
       'keyword':{'type':'string'},
       'keyword_type':{'type':'string','enum':['PROCESS','ACTIVITY','PRECONDITION','CONTROL','FAILURE_MODE','ROLE','CERTIFICATION','RESPONSIBILITY','SYSTEM','SLA']},
       'section_ref':{'type':'string'},'canonical_name':{'type':'string'}},
       'required':['keyword','keyword_type','section_ref','canonical_name']}}},'required':['keywords']}}) R
  FROM DOCUMENT_PARSED p CROSS JOIN vl
), kw AS (
  SELECT x.DOC_ID, f.value:keyword::STRING KEYWORD, f.value:keyword_type::STRING KT, f.value:section_ref::STRING SR, TRIM(f.value:canonical_name::STRING) CN
  FROM x, LATERAL FLATTEN(input => x.R:keywords) f
)
SELECT kw.DOC_ID, kw.KEYWORD, kw.KT, kw.SR, v.ENTITY_TYPE, v.ENTITY_ID
FROM kw LEFT JOIN VOCAB_TMP v ON LOWER(v.NAME) = LOWER(kw.CN)
QUALIFY ROW_NUMBER() OVER (PARTITION BY kw.DOC_ID, kw.KEYWORD, kw.KT ORDER BY IFF(v.ENTITY_TYPE = kw.KT, 0, 1)) = 1;

-- ---------- Map keywords to canonical entities within their type ----------
-- (the model often echoes the "TYPE: name" prefix in canonical_name, so map on the keyword itself)
UPDATE DOCUMENT_KEYWORD k SET CANONICAL_ENTITY_TYPE = m.ENTITY_TYPE, CANONICAL_ENTITY_ID = m.ENTITY_ID
FROM (
  SELECT k2.KEYWORD, k2.KEYWORD_TYPE, v.ENTITY_TYPE, v.ENTITY_ID
  FROM (SELECT DISTINCT KEYWORD, KEYWORD_TYPE FROM DOCUMENT_KEYWORD) k2
  JOIN VOCAB_TMP v ON v.ENTITY_TYPE = k2.KEYWORD_TYPE
   AND (LOWER(v.NAME) = LOWER(k2.KEYWORD) OR CONTAINS(LOWER(k2.KEYWORD), LOWER(v.NAME)) OR CONTAINS(LOWER(v.NAME), LOWER(k2.KEYWORD))
        OR JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) >= 90)
  QUALIFY ROW_NUMBER() OVER (PARTITION BY k2.KEYWORD, k2.KEYWORD_TYPE
          ORDER BY IFF(LOWER(v.NAME) = LOWER(k2.KEYWORD), 0, 1), JAROWINKLER_SIMILARITY(LOWER(k2.KEYWORD), LOWER(v.NAME)) DESC) = 1
) m
WHERE k.KEYWORD = m.KEYWORD AND k.KEYWORD_TYPE = m.KEYWORD_TYPE;

DROP TABLE IF EXISTS VOCAB_TMP;

-- ---------- Which document versions define which entity (document lineage for RCA) ----------
CREATE OR REPLACE VIEW DOCUMENT_ENTITY_COVERAGE
  COMMENT = 'One row per governance document version and canonical entity it mentions; shows which entities a revision added or removed' AS
SELECT d.DOC_ID, d.DOC_CODE, d.TITLE, d.VERSION, d.EFFECTIVE_DATE, d.SUPERSEDED_BY_DOC_ID,
       k.CANONICAL_ENTITY_TYPE, k.CANONICAL_ENTITY_ID, MIN(k.KEYWORD) KEYWORD, COUNT(*) MENTIONS
FROM GOVERNANCE_DOCUMENT d JOIN DOCUMENT_KEYWORD k ON k.DOC_ID = d.DOC_ID
WHERE k.CANONICAL_ENTITY_ID IS NOT NULL
GROUP BY 1,2,3,4,5,6,7,8;

-- ---------- Match-rate check ----------
SELECT KEYWORD_TYPE, COUNT(*) N, ROUND(AVG(IFF(CANONICAL_ENTITY_ID IS NOT NULL,1,0))*100,1) PCT_MAPPED
FROM DOCUMENT_KEYWORD GROUP BY 1 ORDER BY 2 DESC;
