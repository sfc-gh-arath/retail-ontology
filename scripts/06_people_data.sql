-- People layer data: roles, skills, certifications, requirements, employees (no PII)
-- Run after 02_data_* and 05_people_schema.sql. Reads the corporate seed MERCHANT_ORG.EMPLOYEE_SRC
-- (created by 02_data_merchant_product.sql), loads PEOPLE.EMPLOYEE, then replaces it with the
-- MERCHANT_ORG.EMPLOYEE view at the end of this script.
USE WAREHOUSE RETAIL_BON_WH;
USE SCHEMA RETAIL_BON.PEOPLE;

-- ---------- ROLE ----------
INSERT OVERWRITE INTO ROLE VALUES
 (101,'Merchandising Director','Leadership','Merchandising','DIRECTOR',FALSE),
 (102,'Merchandising Manager','Leadership','Merchandising','MANAGER',FALSE),
 (103,'Buyer','Merchandising','Merchandising','SPECIALIST',FALSE),
 (104,'Merchandiser','Merchandising','Merchandising','ANALYST',FALSE),
 (105,'Marketing Director','Leadership','Marketing','DIRECTOR',FALSE),
 (106,'Marketing Manager','Leadership','Marketing','MANAGER',FALSE),
 (107,'Marketing Specialist','Marketing','Marketing','SPECIALIST',FALSE),
 (108,'Marketing Analyst','Marketing','Marketing','ANALYST',FALSE),
 (109,'Operations Director','Leadership','Operations','DIRECTOR',FALSE),
 (110,'Operations Manager','Leadership','Operations','MANAGER',FALSE),
 (111,'Supply Chain Planner','Operations','Operations','SPECIALIST',FALSE),
 (112,'Operations Analyst','Operations','Operations','ANALYST',FALSE),
 (113,'Finance Director','Leadership','Finance','DIRECTOR',FALSE),
 (114,'Finance Manager','Leadership','Finance','MANAGER',FALSE),
 (115,'Dispute Analyst','Finance','Finance','SPECIALIST',FALSE),
 (116,'Financial Analyst','Finance','Finance','ANALYST',FALSE),
 (117,'Customer Service Director','Leadership','Customer Service','DIRECTOR',FALSE),
 (118,'Customer Service Manager','Leadership','Customer Service','MANAGER',FALSE),
 (119,'Refund Approver','Customer Service','Customer Service','SPECIALIST',FALSE),
 (120,'Customer Service Analyst','Customer Service','Customer Service','ANALYST',FALSE),
 (201,'Site Manager','Site Leadership','Operations','MANAGER',TRUE),
 (202,'Shift Supervisor','Site Leadership','Operations','SUPERVISOR',TRUE),
 (203,'Picker','Fulfillment','Operations','ASSOCIATE',TRUE),
 (204,'Packer','Fulfillment','Operations','ASSOCIATE',TRUE),
 (205,'Receiving Associate','Inbound','Operations','ASSOCIATE',TRUE),
 (206,'Return Inspector','Reverse Logistics','Operations','ASSOCIATE',TRUE),
 (207,'Inventory Control Associate','Inventory','Operations','ASSOCIATE',TRUE),
 (208,'Store Associate','Store','Operations','ASSOCIATE',TRUE);

-- ---------- SKILL ----------
INSERT OVERWRITE INTO SKILL VALUES
 (1,'Order Picking','Fulfillment',FALSE),(2,'RF Scanner Operation','Fulfillment',FALSE),(3,'Apparel Sizing','Product Handling',TRUE),
 (4,'Packing and Damage Prevention','Fulfillment',FALSE),(5,'Fragile Goods Handling','Product Handling',TRUE),(6,'Forklift Operation','Equipment',TRUE),
 (7,'Receiving and Put-away','Inbound',TRUE),(8,'Inventory Cycle Counting','Inventory',FALSE),(9,'Return Grading','Reverse Logistics',TRUE),
 (10,'WMS Navigation','Systems',FALSE),(11,'Hazmat Handling','Compliance',TRUE),(12,'Workplace Safety','Compliance',TRUE),
 (13,'POS Operation','Store',FALSE),(14,'Customer Service','Store',FALSE),(15,'Visual Merchandising','Store',FALSE),(16,'Product Knowledge','Store',FALSE),
 (17,'Shift Scheduling','Leadership',FALSE),(18,'Team Leadership','Leadership',FALSE),(19,'Labor Planning','Leadership',FALSE),
 (20,'Demand Forecasting','Planning',FALSE),(21,'Vendor Negotiation','Merchandising',FALSE),(22,'Assortment Planning','Merchandising',FALSE),
 (23,'Pricing Strategy','Merchandising',TRUE),(24,'Promotion Planning','Marketing',FALSE),(25,'Campaign Analytics','Marketing',FALSE),
 (26,'Data Analysis','Analytics',FALSE),(27,'Financial Reporting','Finance',FALSE),(28,'Chargeback Dispute Management','Finance',TRUE),
 (29,'Refund Policy Compliance','Customer Service',TRUE),(30,'Fraud Detection','Finance',FALSE),(31,'Customer Escalation Handling','Customer Service',FALSE),
 (32,'Supply Chain Planning','Planning',TRUE),(33,'Product Data Stewardship','Data',TRUE);

-- ---------- CERTIFICATION (internal programs; names are illustrative) ----------
INSERT OVERWRITE INTO CERTIFICATION VALUES
 (1,'Apparel Sizing and Fit Certification','Internal Academy',24,3),
 (2,'Forklift Operator License','External Safety Provider',36,6),
 (3,'Receiving and Put-away Certification','Internal Academy',24,7),
 (4,'Hazmat Shipping Certification','External Compliance Provider',24,11),
 (5,'Return Grading Certification','Internal Academy',24,9),
 (6,'Workplace Safety Certification','External Safety Provider',12,12),
 (7,'Fragile Goods Packing Certification','Internal Academy',24,5),
 (8,'Supply Chain Professional Certification','External Professional Body',36,32),
 (9,'Chargeback Dispute Specialist','Internal Academy',24,28),
 (10,'Refund Authority Level 2','Internal Academy',12,29),
 (11,'Pricing Professional Certification','External Professional Body',36,23),
 (12,'Product Data Steward Certification','Internal Academy',24,33);

-- ---------- RESPONSIBILITY ----------
INSERT OVERWRITE INTO RESPONSIBILITY VALUES
 (1,'Pick orders','Order Fulfillment'),(2,'Pack orders','Order Fulfillment'),(3,'Verify barcode and SKU','Order Fulfillment'),
 (4,'Hand off to carrier','Order Fulfillment'),(5,'Receive inbound freight','Inbound Receiving'),(6,'Put away stock','Inbound Receiving'),
 (7,'Cycle count inventory','Inventory Control'),(8,'Inspect returns','Reverse Logistics'),(9,'Grade returned items','Reverse Logistics'),
 (10,'Restock returned items','Reverse Logistics'),(11,'Supervise shift','Site Operations'),(12,'Manage site operations','Site Operations'),
 (13,'Serve in-store customers','Store Operations'),(14,'Create purchase orders','Procurement'),(15,'Plan assortment','Merchandising'),
 (16,'Set prices','Merchandising'),(17,'Plan promotions','Marketing'),(18,'Maintain product data','Product Data'),
 (19,'Analyze campaign performance','Marketing'),(20,'Forecast demand','Planning'),(21,'Approve refunds','Customer Service'),
 (22,'Handle chargeback disputes','Finance'),(23,'Reconcile payouts','Finance'),(24,'Resolve customer escalations','Customer Service'),
 (25,'Lead team','Leadership');

-- ---------- ROLE_SKILL_REQUIREMENT ----------
INSERT OVERWRITE INTO ROLE_SKILL_REQUIREMENT
SELECT column1, column2, column3 FROM VALUES
 (101,22,4),(101,18,5),(101,21,4),(102,22,4),(102,18,4),(103,21,4),(103,20,3),(103,32,3),(104,22,3),(104,23,3),(104,33,3),
 (105,24,4),(105,18,5),(106,24,4),(106,18,4),(107,24,3),(107,25,3),(108,25,3),(108,26,4),
 (109,32,4),(109,18,5),(110,32,4),(110,19,4),(111,32,4),(111,20,4),(112,26,4),(112,20,3),
 (113,27,4),(113,18,5),(114,27,4),(114,18,4),(115,28,4),(115,30,3),(116,27,3),(116,26,3),
 (117,31,4),(117,18,5),(118,31,4),(118,18,4),(119,29,4),(119,30,3),(120,31,3),(120,26,3),
 (201,18,4),(201,19,4),(201,12,4),(201,10,3),(202,17,3),(202,18,3),(202,12,4),(202,10,3),
 (203,1,3),(203,2,3),(203,3,3),(203,12,3),(203,10,2),
 (204,4,3),(204,5,3),(204,11,2),(204,12,3),
 (205,7,3),(205,6,3),(205,2,3),(205,12,3),
 (206,9,3),(206,3,3),(206,10,2),(206,12,3),
 (207,8,3),(207,10,3),(207,2,3),(207,12,3),
 (208,13,3),(208,14,3),(208,16,3),(208,3,2),(208,15,2);

-- ---------- ROLE_CERTIFICATION_REQUIREMENT ----------
INSERT OVERWRITE INTO ROLE_CERTIFICATION_REQUIREMENT
SELECT column1, column2, column3 FROM VALUES
 (203,1,TRUE),(203,6,TRUE),(204,7,TRUE),(204,4,TRUE),(204,6,TRUE),(205,3,TRUE),(205,2,TRUE),(205,6,TRUE),
 (206,5,TRUE),(206,1,TRUE),(206,6,TRUE),(207,6,TRUE),(202,6,TRUE),(201,6,TRUE),(201,8,FALSE),(208,1,FALSE),
 (103,8,FALSE),(104,11,TRUE),(104,12,TRUE),(111,8,TRUE),(115,9,TRUE),(119,10,TRUE);

-- ---------- EMPLOYEE: corporate (migrated from MERCHANT_ORG.EMPLOYEE, FULL_NAME dropped) ----------
INSERT OVERWRITE INTO EMPLOYEE
WITH src AS (
  SELECT e.EMPLOYEE_ID, e.MERCHANT_ID, e.ORG_UNIT_ID, e.LOCATION_ID, e.HIRE_DATE, e.IS_ACTIVE, o.FUNCTION,
         SPLIT_PART(e.JOB_TITLE, ' ', -1) AS LVL
  FROM RETAIL_BON.MERCHANT_ORG.EMPLOYEE_SRC e JOIN RETAIL_BON.MERCHANT_ORG.ORG_UNIT o ON o.ORG_UNIT_ID = e.ORG_UNIT_ID
), corp AS (
  SELECT s.*, r.ROLE_ID, r.ROLE_NAME, r.ROLE_LEVEL
  FROM src s JOIN ROLE r ON r.FUNCTION = s.FUNCTION AND r.IS_FRONTLINE = FALSE
   AND r.ROLE_LEVEL = DECODE(s.LVL,'Director','DIRECTOR','Manager','MANAGER','Specialist','SPECIALIST','ANALYST')
)
SELECT EMPLOYEE_ID, MERCHANT_ID, ORG_UNIT_ID, LOCATION_ID, ROLE_ID, NULL, ROLE_NAME, 'CORPORATE', 'FULL_TIME', 'OFFICE_HOURS',
       HIRE_DATE, NULL, IS_ACTIVE
FROM corp;

-- ---------- EMPLOYEE: frontline (IDs 5001+, clear of the corporate ID range which runs to ~1600) ----------
INSERT INTO EMPLOYEE
WITH staffing AS (
  SELECT l.LOCATION_ID, l.LOCATION_TYPE, s.ROLE_ID, s.HC
  FROM RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION l
  JOIN (SELECT column1 KIND, column2 ROLE_ID, column3 HC FROM VALUES
        ('DC',201,1),('DC',202,3),('DC',203,18),('DC',204,10),('DC',205,6),('DC',206,4),('DC',207,3),
        ('STORE',201,1),('STORE',202,2),('STORE',208,30),('STORE',203,6),('STORE',204,4),('STORE',205,3),('STORE',206,3),('STORE',207,2)) s
    ON s.KIND = IFF(l.LOCATION_TYPE = 'RETAIL_STORE','STORE','DC')
), rows_ AS (
  SELECT st.LOCATION_ID, st.ROLE_ID, g.N
  FROM staffing st, LATERAL (SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) N FROM TABLE(GENERATOR(ROWCOUNT => 30))) g
  WHERE g.N <= st.HC
), numbered AS (
  SELECT 5000 + ROW_NUMBER() OVER (ORDER BY LOCATION_ID, ROLE_ID, N) AS EMPLOYEE_ID, LOCATION_ID, ROLE_ID, N FROM rows_
)
SELECT n.EMPLOYEE_ID,
       MOD(n.EMPLOYEE_ID, 5) + 1 AS MERCHANT_ID,
       NULL,
       n.LOCATION_ID, n.ROLE_ID, NULL, r.ROLE_NAME, 'FRONTLINE',
       CASE WHEN n.ROLE_ID IN (201,202) THEN 'FULL_TIME'
            WHEN MOD(ABS(HASH(n.EMPLOYEE_ID,'emp')),10) < 6 THEN 'FULL_TIME'
            WHEN MOD(ABS(HASH(n.EMPLOYEE_ID,'emp')),10) < 9 THEN 'PART_TIME' ELSE 'SEASONAL' END,
       IFF(n.ROLE_ID = 201, 'DAY', ARRAY_CONSTRUCT('DAY','EVENING','NIGHT','WEEKEND')[MOD(ABS(HASH(n.EMPLOYEE_ID,'shift')),4)]::STRING),
       DATEADD(day, -(MOD(ABS(HASH(n.EMPLOYEE_ID,'hire')), 1800) + 20), '2026-10-01'::DATE),
       NULL,
       IFF(n.ROLE_ID IN (201,202), TRUE, MOD(ABS(HASH(n.EMPLOYEE_ID,'act')),100) >= 6)
FROM numbered n JOIN ROLE r ON r.ROLE_ID = n.ROLE_ID;

-- Frontline staff belong to the Operations org unit of their merchant
UPDATE EMPLOYEE e SET ORG_UNIT_ID = o.ORG_UNIT_ID
FROM RETAIL_BON.MERCHANT_ORG.ORG_UNIT o
WHERE e.WORKER_TYPE = 'FRONTLINE' AND o.MERCHANT_ID = e.MERCHANT_ID AND o.FUNCTION = 'Operations';

-- Tenure band (as of 2026-10-31, the end of the demo data window)
UPDATE EMPLOYEE SET TENURE_BAND = CASE
  WHEN DATEDIFF(day, HIRE_DATE, '2026-10-31'::DATE) < 365 THEN '<1 yr'
  WHEN DATEDIFF(day, HIRE_DATE, '2026-10-31'::DATE) < 365*3 THEN '1-3 yrs'
  WHEN DATEDIFF(day, HIRE_DATE, '2026-10-31'::DATE) < 365*5 THEN '3-5 yrs' ELSE '5+ yrs' END;

-- ---------- Manager hierarchy ----------
-- Corporate: managers report to the unit director; specialists/analysts report to the unit manager (else director)
UPDATE EMPLOYEE e SET MANAGER_EMPLOYEE_ID = m.MGR
FROM (
  SELECT e2.EMPLOYEE_ID,
         CASE WHEN r.ROLE_LEVEL = 'MANAGER' THEN d.DIR ELSE COALESCE(mg.MGR, d.DIR) END AS MGR
  FROM EMPLOYEE e2 JOIN ROLE r ON r.ROLE_ID = e2.ROLE_ID
  LEFT JOIN (SELECT e3.ORG_UNIT_ID, MIN(e3.EMPLOYEE_ID) DIR FROM EMPLOYEE e3 JOIN ROLE r3 ON r3.ROLE_ID = e3.ROLE_ID
             WHERE r3.ROLE_LEVEL = 'DIRECTOR' AND e3.WORKER_TYPE = 'CORPORATE' GROUP BY 1) d ON d.ORG_UNIT_ID = e2.ORG_UNIT_ID
  LEFT JOIN (SELECT e3.ORG_UNIT_ID, MIN(e3.EMPLOYEE_ID) MGR FROM EMPLOYEE e3 JOIN ROLE r3 ON r3.ROLE_ID = e3.ROLE_ID
             WHERE r3.ROLE_LEVEL = 'MANAGER' AND e3.WORKER_TYPE = 'CORPORATE' GROUP BY 1) mg ON mg.ORG_UNIT_ID = e2.ORG_UNIT_ID
  WHERE e2.WORKER_TYPE = 'CORPORATE' AND r.ROLE_LEVEL <> 'DIRECTOR'
) m
WHERE e.EMPLOYEE_ID = m.EMPLOYEE_ID AND m.MGR <> e.EMPLOYEE_ID;

-- Frontline: site manager -> operations director of merchant 1 (network head of operations);
-- supervisors -> site manager; associates -> a supervisor at the same site (round robin)
UPDATE EMPLOYEE e SET MANAGER_EMPLOYEE_ID = m.MGR
FROM (
  WITH sm AS (SELECT LOCATION_ID, EMPLOYEE_ID SM FROM EMPLOYEE WHERE ROLE_ID = 201),
       sup AS (SELECT LOCATION_ID, EMPLOYEE_ID SUP, ROW_NUMBER() OVER (PARTITION BY LOCATION_ID ORDER BY EMPLOYEE_ID) - 1 K,
                      COUNT(*) OVER (PARTITION BY LOCATION_ID) CNT FROM EMPLOYEE WHERE ROLE_ID = 202),
       opsdir AS (SELECT MIN(EMPLOYEE_ID) D FROM EMPLOYEE WHERE ROLE_ID IN (109,110))
  SELECT e2.EMPLOYEE_ID,
         CASE WHEN e2.ROLE_ID = 201 THEN (SELECT D FROM opsdir)
              WHEN e2.ROLE_ID = 202 THEN sm.SM
              ELSE sup.SUP END AS MGR
  FROM EMPLOYEE e2
  LEFT JOIN sm ON sm.LOCATION_ID = e2.LOCATION_ID
  LEFT JOIN sup ON sup.LOCATION_ID = e2.LOCATION_ID AND sup.K = MOD(e2.EMPLOYEE_ID, sup.CNT)
  WHERE e2.WORKER_TYPE = 'FRONTLINE'
) m
WHERE e.EMPLOYEE_ID = m.EMPLOYEE_ID;

-- ---------- EMPLOYEE_CERTIFICATION ----------
-- Pickers hold the Apparel Sizing certification ~55% of the time (planted signal); other required certs ~80%.
INSERT OVERWRITE INTO EMPLOYEE_CERTIFICATION
WITH req AS (
  SELECT e.EMPLOYEE_ID, e.HIRE_DATE, rc.CERTIFICATION_ID, c.VALIDITY_MONTHS, e.ROLE_ID,
         MOD(ABS(HASH(e.EMPLOYEE_ID, rc.CERTIFICATION_ID, 'hold')), 100) AS H
  FROM EMPLOYEE e JOIN ROLE_CERTIFICATION_REQUIREMENT rc ON rc.ROLE_ID = e.ROLE_ID
  JOIN CERTIFICATION c ON c.CERTIFICATION_ID = rc.CERTIFICATION_ID
), held AS (
  SELECT *, GREATEST(HIRE_DATE, DATEADD(day, -MOD(ABS(HASH(EMPLOYEE_ID, CERTIFICATION_ID, 'iss')), 900), '2026-09-30'::DATE)) AS ISSUED
  FROM req
  WHERE H < CASE WHEN ROLE_ID = 203 AND CERTIFICATION_ID = 1 THEN 55
                 WHEN ROLE_ID = 205 AND CERTIFICATION_ID = 3 THEN 60
                 WHEN ROLE_ID = 206 AND CERTIFICATION_ID = 5 THEN 65 ELSE 80 END
)
SELECT EMPLOYEE_ID, CERTIFICATION_ID, ISSUED, DATEADD(month, VALIDITY_MONTHS, ISSUED),
       IFF(DATEADD(month, VALIDITY_MONTHS, ISSUED) < '2026-10-31'::DATE, 'EXPIRED', 'ACTIVE')
FROM held;

-- ---------- EMPLOYEE_SKILL ----------
-- Required skills: proficiency around the role minimum; certified employees score higher on the certified skill.
INSERT OVERWRITE INTO EMPLOYEE_SKILL
WITH req AS (
  SELECT e.EMPLOYEE_ID, rs.SKILL_ID, rs.MIN_PROFICIENCY,
         MAX(IFF(ec.STATUS = 'ACTIVE', 1, 0)) AS HAS_CERT,
         MAX(IFF(c.CERTIFICATION_ID IS NOT NULL, 1, 0)) AS CERTIFIABLE_FOR_ROLE
  FROM EMPLOYEE e JOIN ROLE_SKILL_REQUIREMENT rs ON rs.ROLE_ID = e.ROLE_ID
  LEFT JOIN (SELECT c0.CERTIFICATION_ID, c0.SKILL_ID, r2.ROLE_ID FROM CERTIFICATION c0
             JOIN ROLE_CERTIFICATION_REQUIREMENT r2 ON r2.CERTIFICATION_ID = c0.CERTIFICATION_ID) c
       ON c.SKILL_ID = rs.SKILL_ID AND c.ROLE_ID = e.ROLE_ID
  LEFT JOIN EMPLOYEE_CERTIFICATION ec ON ec.EMPLOYEE_ID = e.EMPLOYEE_ID AND ec.CERTIFICATION_ID = c.CERTIFICATION_ID
  GROUP BY 1,2,3
), extra AS (
  SELECT e.EMPLOYEE_ID, s.SKILL_ID, NULL::NUMBER AS MIN_PROFICIENCY, 0 AS HAS_CERT, 0 AS CERTIFIABLE_FOR_ROLE
  FROM EMPLOYEE e JOIN SKILL s ON MOD(ABS(HASH(e.EMPLOYEE_ID, s.SKILL_ID, 'x')), 100) < 6
  WHERE NOT EXISTS (SELECT 1 FROM ROLE_SKILL_REQUIREMENT r WHERE r.ROLE_ID = e.ROLE_ID AND r.SKILL_ID = s.SKILL_ID)
), alls AS (SELECT * FROM req UNION ALL SELECT * FROM extra)
SELECT EMPLOYEE_ID, SKILL_ID,
       LEAST(5, GREATEST(1,
         CASE WHEN CERTIFIABLE_FOR_ROLE = 1 AND HAS_CERT = 0 THEN 1 + MOD(ABS(HASH(EMPLOYEE_ID, SKILL_ID, 'p')), 2)
              WHEN CERTIFIABLE_FOR_ROLE = 1 AND HAS_CERT = 1 THEN MIN_PROFICIENCY + MOD(ABS(HASH(EMPLOYEE_ID, SKILL_ID, 'p')), 2)
              WHEN MIN_PROFICIENCY IS NOT NULL THEN MIN_PROFICIENCY - 1 + MOD(ABS(HASH(EMPLOYEE_ID, SKILL_ID, 'p')), 3)
              ELSE 1 + MOD(ABS(HASH(EMPLOYEE_ID, SKILL_ID, 'p')), 4) END)),
       DATEADD(day, -MOD(ABS(HASH(EMPLOYEE_ID, SKILL_ID, 'd')), 300), '2026-09-30'::DATE)
FROM alls;

-- ---------- Replace MERCHANT_ORG.EMPLOYEE with a PII-free view over PEOPLE.EMPLOYEE ----------
DROP TABLE IF EXISTS RETAIL_BON.MERCHANT_ORG.EMPLOYEE_SRC;
CREATE OR REPLACE VIEW RETAIL_BON.MERCHANT_ORG.EMPLOYEE
  COMMENT = 'Merchant employees (view over RETAIL_BON.PEOPLE.EMPLOYEE; no names or PII)' AS
SELECT EMPLOYEE_ID, ORG_UNIT_ID, MERCHANT_ID, JOB_TITLE, HIRE_DATE, LOCATION_ID, IS_ACTIVE,
       ROLE_ID, MANAGER_EMPLOYEE_ID, WORKER_TYPE, EMPLOYMENT_TYPE, SHIFT_PATTERN, TENURE_BAND
FROM RETAIL_BON.PEOPLE.EMPLOYEE;

-- ---------- EMPLOYEE_PROFILE: one row per employee with role and competency flags ----------
CREATE OR REPLACE VIEW RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE
  COMMENT = 'Employee with role, key certification flags and skill-gap counts (no PII). Used as the employee reference in domain semantic views.' AS
WITH cert AS (
  SELECT EMPLOYEE_ID,
         MAX(IFF(CERTIFICATION_ID = 1 AND STATUS = 'ACTIVE', 1, 0)) HAS_APPAREL_SIZING_CERT,
         MAX(IFF(CERTIFICATION_ID = 7 AND STATUS = 'ACTIVE', 1, 0)) HAS_FRAGILE_GOODS_CERT,
         MAX(IFF(CERTIFICATION_ID = 5 AND STATUS = 'ACTIVE', 1, 0)) HAS_RETURN_GRADING_CERT,
         MAX(IFF(CERTIFICATION_ID = 3 AND STATUS = 'ACTIVE', 1, 0)) HAS_RECEIVING_CERT,
         MAX(IFF(CERTIFICATION_ID = 9 AND STATUS = 'ACTIVE', 1, 0)) HAS_DISPUTE_CERT,
         MAX(IFF(CERTIFICATION_ID = 10 AND STATUS = 'ACTIVE', 1, 0)) HAS_REFUND_AUTHORITY_CERT
  FROM RETAIL_BON.PEOPLE.EMPLOYEE_CERTIFICATION GROUP BY 1
), cert_gap AS (
  SELECT e.EMPLOYEE_ID, COUNT(*) MISSING_MANDATORY_CERTS
  FROM RETAIL_BON.PEOPLE.EMPLOYEE e
  JOIN RETAIL_BON.PEOPLE.ROLE_CERTIFICATION_REQUIREMENT rc ON rc.ROLE_ID = e.ROLE_ID AND rc.IS_MANDATORY
  LEFT JOIN RETAIL_BON.PEOPLE.EMPLOYEE_CERTIFICATION ec ON ec.EMPLOYEE_ID = e.EMPLOYEE_ID AND ec.CERTIFICATION_ID = rc.CERTIFICATION_ID AND ec.STATUS = 'ACTIVE'
  WHERE ec.EMPLOYEE_ID IS NULL GROUP BY 1
), skill_gap AS (
  SELECT e.EMPLOYEE_ID, COUNT(*) SKILL_GAP_COUNT
  FROM RETAIL_BON.PEOPLE.EMPLOYEE e
  JOIN RETAIL_BON.PEOPLE.ROLE_SKILL_REQUIREMENT rs ON rs.ROLE_ID = e.ROLE_ID
  LEFT JOIN RETAIL_BON.PEOPLE.EMPLOYEE_SKILL es ON es.EMPLOYEE_ID = e.EMPLOYEE_ID AND es.SKILL_ID = rs.SKILL_ID
  WHERE COALESCE(es.PROFICIENCY, 0) < rs.MIN_PROFICIENCY GROUP BY 1
)
SELECT e.EMPLOYEE_ID, e.MERCHANT_ID, e.ORG_UNIT_ID, e.LOCATION_ID, e.ROLE_ID, r.ROLE_NAME, r.ROLE_FAMILY, r.ROLE_LEVEL,
       e.MANAGER_EMPLOYEE_ID, e.WORKER_TYPE, e.EMPLOYMENT_TYPE, e.SHIFT_PATTERN, e.TENURE_BAND, e.HIRE_DATE, e.IS_ACTIVE,
       COALESCE(c.HAS_APPAREL_SIZING_CERT,0) HAS_APPAREL_SIZING_CERT, COALESCE(c.HAS_FRAGILE_GOODS_CERT,0) HAS_FRAGILE_GOODS_CERT,
       COALESCE(c.HAS_RETURN_GRADING_CERT,0) HAS_RETURN_GRADING_CERT, COALESCE(c.HAS_RECEIVING_CERT,0) HAS_RECEIVING_CERT,
       COALESCE(c.HAS_DISPUTE_CERT,0) HAS_DISPUTE_CERT, COALESCE(c.HAS_REFUND_AUTHORITY_CERT,0) HAS_REFUND_AUTHORITY_CERT,
       COALESCE(g.MISSING_MANDATORY_CERTS,0) MISSING_MANDATORY_CERTS, COALESCE(s.SKILL_GAP_COUNT,0) SKILL_GAP_COUNT
FROM RETAIL_BON.PEOPLE.EMPLOYEE e
JOIN RETAIL_BON.PEOPLE.ROLE r ON r.ROLE_ID = e.ROLE_ID
LEFT JOIN cert c ON c.EMPLOYEE_ID = e.EMPLOYEE_ID
LEFT JOIN cert_gap g ON g.EMPLOYEE_ID = e.EMPLOYEE_ID
LEFT JOIN skill_gap s ON s.EMPLOYEE_ID = e.EMPLOYEE_ID;
