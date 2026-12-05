-- People layer ontology: new 'Retail BON - People' domain, nodes, relationships and representations.
-- Run after 03 (PEOPLE_SV) and 08. Each SELECT is a separate ontology write; run top to bottom in ONE session
-- (the approve step uses the CURRENT_SESSION filter). Non-CUSTOM edges pass '' as label: NULL labels fail in this account.
-- The existing Employee node stays in 'Retail BON - Merchant & Organization' (nodes cannot change domain);
-- its definition is updated through an edit card and it is linked to the People nodes.

-- ---------- Domain ----------
SELECT SYSTEM$CREATE_ONTOLOGY_DOMAIN('Retail BON - People',
  'Workforce competency model for Retail BON: roles, skills, certifications, reviews, extracted keywords and the operational tasks employees perform.');

-- ---------- Entity nodes ----------
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Role","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A job role an Employee holds, such as Picker, Packer, Receiving Associate, Return Inspector, Buyer, Merchandiser, Refund Approver or Dispute Analyst. A Role requires Skills at a minimum proficiency and requires Certifications, and is accountable for Responsibilities. Described by a Job Description.",
 "synonyms":["job role","position","job title"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Skill","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A capability an Employee has, assessed on a 1-5 proficiency scale (for example Apparel Sizing, Fragile Goods Handling, Return Grading, Receiving and Put-away). Roles require Skills at a minimum proficiency; a shortfall is a Skill Gap. Some Skills are verified by a Certification.",
 "synonyms":["competency","capability","proficiency"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Certification","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A credential that verifies a Skill, held by an Employee with an issue date, expiry date and status (ACTIVE or EXPIRED). Roles require mandatory Certifications, for example the Apparel Sizing and Fit Certification for Pickers. Missing certifications lower Certification Coverage.",
 "synonyms":["credential","license","qualification"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Responsibility","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A canonical unit of work a Role is accountable for, such as Pick orders, Inspect returns, Receive inbound freight, Approve refunds or Handle chargeback disputes. Responsibilities link the People layer to process activities and are a mapping target for Extracted Keywords.",
 "synonyms":["duty","accountability"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Behavior","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A canonical workplace behavior observed in Performance Reviews: Attendance and Punctuality, Communication, Teamwork, Reliability, Accuracy, Peak Volume Performance, Coachability or Meets Expectations. A mapping target for Extracted Keywords.",
 "synonyms":["work behavior","conduct"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Job Description","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"The long-form description of a Role, listing its Responsibilities, required Skills and required Certifications. Keywords are extracted from it with AI and mapped to Skill, Certification and Responsibility.",
 "synonyms":["JD","role description"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Performance Review","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A half-year evaluation of an Employee by their manager, with a 1-5 rating and free text that contains no names. Extracted Keywords capture strengths, gaps, skills and behaviors from the text.",
 "synonyms":["appraisal","performance evaluation","review"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Extracted Keyword","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A keyword extracted by AI from a Performance Review or Job Description, typed as STRENGTH, GAP, SKILL, BEHAVIOR, RESPONSIBILITY, TOOL or CERTIFICATION with a sentiment, and mapped to a canonical Skill, Certification, Responsibility or Behavior. It is the entity-mapping link between free text and the People graph.",
 "synonyms":["review keyword","JD keyword","text keyword"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Employee Task","domainName":"Retail BON - People","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"One operational task an Employee performed: PICK or PACK of a Shipment, RETURN_INSPECTION of an Order Return, PO_RECEIPT or PO_BUYING of a Purchase Order, REFUND_APPROVAL of a Refund, or CHARGEBACK_HANDLING of a Chargeback. Each task carries incident flags (wrong-size apparel return, damage, pending return, short receipt, lost dispute) used for root cause and skill-mismatch analysis.",
 "synonyms":["task performed","work activity","task execution"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Skill Gap","domainName":"Retail BON - People","itemKind":"TERM","sourceType":"MANUAL",
 "description":"A required Skill for an Employee Role where the Employee assessed proficiency is below the Role minimum. Skill Gaps, together with missing Certifications, explain incident rates on Employee Tasks.",
 "synonyms":["competency gap","skills gap"]}');

-- ---------- Metric nodes ----------
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Certification Coverage","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Employees who hold every mandatory Certification for their Role (active status). Falls when Certifications expire or new hires are not yet certified. Low coverage among Pickers raises the Wrong-Size Return Rate.",
 "formula":"AVG(IFF(MISSING_MANDATORY_CERTS = 0, 1, 0))","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE","synonyms":["fully certified rate","compliance rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Expired Certifications","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Number of Employee Certifications whose expiry date has passed. Expired Certifications reduce Certification Coverage.",
 "formula":"SUM(IFF(STATUS = ''EXPIRED'', 1, 0))","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_CERTIFICATION","synonyms":["lapsed certifications"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Total Skill Gaps","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Count of Skill Gaps: required Skills where Employee proficiency is below the Role minimum, summed over Employees.",
 "formula":"SUM(SKILL_GAP_COUNT)","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE","synonyms":["skill gap count"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Average Review Rating","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Average 1-5 rating across Performance Reviews. Falls as Skill Gaps and missing Certifications rise.",
 "formula":"AVG(RATING)","formulaSource":"RETAIL_BON.PEOPLE.PERFORMANCE_REVIEW","synonyms":["average performance rating"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Task Incident Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Employee Tasks with any incident (wrong-size apparel return, damage return, pending return, short receipt or lost dispute). Rises with Skill Gaps and low Certification Coverage.",
 "formula":"AVG(INCIDENT_FLAG)","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["incident rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Wrong-Size Return Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of PICK Employee Tasks whose order had an Apparel WRONG_SIZE Order Return. Rises when Pickers lack the Apparel Sizing and Fit Certification; a driver of Return Rate.",
 "formula":"AVG(WRONG_SIZE_APPAREL_FLAG) WHERE TASK_TYPE = ''PICK''","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["sizing error rate","wrong size rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Damage Return Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of PACK Employee Tasks whose order had a DAMAGED Order Return. Rises when Packers lack the Fragile Goods Packing Certification; a driver of Return Rate.",
 "formula":"AVG(DAMAGED_FLAG) WHERE TASK_TYPE = ''PACK''","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["damaged return rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Pending Return Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of RETURN_INSPECTION Employee Tasks where the Order Return is still PENDING. Rises when Return Inspectors lack the Return Grading Certification and delays Refunds.",
 "formula":"AVG(PENDING_FLAG) WHERE TASK_TYPE = ''RETURN_INSPECTION''","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["return backlog rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Short Receipt Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of PO_RECEIPT Employee Tasks where the Purchase Order was received short of the ordered quantity. Rises when Receiving Associates lack the Receiving and Put-away Certification; lowers PO Fill Rate.",
 "formula":"AVG(SHORT_RECEIPT_FLAG) WHERE TASK_TYPE = ''PO_RECEIPT''","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["short receipt share"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Dispute Loss Rate","domainName":"Retail BON - People","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of CHARGEBACK_HANDLING Employee Tasks where the Chargeback dispute was LOST. Rises when Dispute Analysts lack the Chargeback Dispute Specialist certification.",
 "formula":"AVG(LOST_DISPUTE_FLAG) WHERE TASK_TYPE = ''CHARGEBACK_HANDLING''","formulaSource":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","synonyms":["chargeback loss rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Frontline Headcount","domainName":"Retail BON - Merchant & Organization","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Number of active FRONTLINE Employees (pickers, packers, receivers, inspectors, inventory control, store associates, shift supervisors and site managers). A subset of Headcount.",
 "formula":"COUNT(DISTINCT IFF(IS_ACTIVE AND WORKER_TYPE = ''FRONTLINE'', EMPLOYEE_ID, NULL))","formulaSource":"RETAIL_BON.MERCHANT_ORG.EMPLOYEE","synonyms":["site staff","warehouse staff"]}');

-- ---------- Approve the new nodes ----------
SELECT SYSTEM$APPROVE_ALL_ONTOLOGY_TERMS('[]', 'ACTIVE', '{"sessionId":"CURRENT_SESSION"}');

-- ---------- Redefine the existing Employee node (edit card, then approve) ----------
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM_UPDATE('Retail BON - Merchant & Organization.Employee', '{
 "description":"A person employed by a Merchant, identified only by EMPLOYEE_ID (no names or PII), assigned to an Org Unit, a Fulfillment Location and a Role, and reporting to a manager Employee. In the People layer an Employee has Skills, holds Certifications, receives Performance Reviews and performs Employee Tasks: picks and packs Shipments, inspects Order Returns, buys and receives Purchase Orders, approves Refunds, handles Chargebacks, owns Promotions, manages Storefronts and enters Product attributes.",
 "synonyms":["staff","associate","worker","team member"],"editSourceType":"MANUAL"}');
SELECT SYSTEM$APPROVE_ONTOLOGY_TERM('Retail BON - Merchant & Organization.Employee');

-- ---------- Relationships (direct ACTIVE) ----------
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - People.Role','CUSTOM','holds role','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - People.Skill','CUSTOM','has skill','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - People.Certification','CUSTOM','holds certification','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - People.Employee Task','CUSTOM','performs','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Role','Retail BON - People.Skill','CUSTOM','requires skill','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Role','Retail BON - People.Certification','CUSTOM','requires certification','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Role','Retail BON - People.Responsibility','CUSTOM','is accountable for','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Job Description','Retail BON - People.Role','CUSTOM','describes','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Certification','Retail BON - People.Skill','CUSTOM','verifies','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Performance Review','Retail BON - Merchant & Organization.Employee','CUSTOM','evaluates','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Performance Review','Retail BON - People.Extracted Keyword','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Job Description','Retail BON - People.Extracted Keyword','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Extracted Keyword','Retail BON - People.Skill','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Extracted Keyword','Retail BON - People.Certification','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Extracted Keyword','Retail BON - People.Responsibility','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Extracted Keyword','Retail BON - People.Behavior','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Skill','Retail BON - People.Skill Gap','DERIVES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Skill Gap','Retail BON - People.Employee Task','CUSTOM','raises incidents on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Orders & Supply Chain.Shipment','CUSTOM','picks or packs','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Orders & Supply Chain.Order Return','CUSTOM','inspects','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Orders & Supply Chain.Purchase Order','CUSTOM','buys or receives','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Finance & Payments.Refund','CUSTOM','approves','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Finance & Payments.Chargeback','CUSTOM','handles','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - Offers, Pricing & Inventory.Promotion','CUSTOM','owns','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - Merchant & Organization.Storefront','CUSTOM','manages','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - Merchant & Organization.Org Unit','CUSTOM','heads','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - Product & Master Data.Product','CUSTOM','enters attributes for','MANUAL');
-- metric links
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Certification Coverage','Retail BON - People.Certification','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Expired Certifications','Retail BON - People.Certification','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Total Skill Gaps','Retail BON - People.Skill Gap','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Average Review Rating','Retail BON - People.Performance Review','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Wrong-Size Return Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Damage Return Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Pending Return Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Short Receipt Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Dispute Loss Rate','Retail BON - People.Employee Task','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Wrong-Size Return Rate','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Damage Return Rate','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Pending Return Rate','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Short Receipt Rate','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Task Incident Rate','Retail BON - People.Dispute Loss Rate','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Certification Coverage','Retail BON - People.Wrong-Size Return Rate','CUSTOM','lowers when coverage rises','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Wrong-Size Return Rate','Retail BON - Orders & Supply Chain.Return Rate','CUSTOM','drives','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Damage Return Rate','Retail BON - Orders & Supply Chain.Return Rate','CUSTOM','drives','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Short Receipt Rate','Retail BON - Orders & Supply Chain.PO Fill Rate','CUSTOM','lowers','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Pending Return Rate','Retail BON - Finance & Payments.Refund','CUSTOM','delays','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Dispute Loss Rate','Retail BON - Finance & Payments.Chargeback Rate','RELATED_TO','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Frontline Headcount','Retail BON - Merchant & Organization.Employee','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Headcount','Retail BON - Merchant & Organization.Frontline Headcount','HAS_VARIANT','','MANUAL');

-- ---------- Representations (Snowflake objects) ----------
-- Employee
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE","objectName":"EMPLOYEE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"VIEW","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE","objectName":"EMPLOYEE_PROFILE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"VIEW","fqn":"RETAIL_BON.MERCHANT_ORG.EMPLOYEE","objectName":"EMPLOYEE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"EMPLOYEE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.ORDERS_SUPPLY_CHAIN.SHIPMENT","dimensionName":"PICKED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.ORDERS_SUPPLY_CHAIN.SHIPMENT","dimensionName":"PACKED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.ORDERS_SUPPLY_CHAIN.ORDER_RETURN","dimensionName":"INSPECTED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.ORDERS_SUPPLY_CHAIN.PURCHASE_ORDER","dimensionName":"BUYER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.ORDERS_SUPPLY_CHAIN.PURCHASE_ORDER","dimensionName":"RECEIVED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.FINANCE_PAYMENTS.REFUND","dimensionName":"APPROVED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.FINANCE_PAYMENTS.CHARGEBACK","dimensionName":"HANDLED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.OFFERS_PRICING_INVENTORY.PROMOTION","dimensionName":"OWNER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.PRODUCT_MDM.PRODUCT_ATTRIBUTE","dimensionName":"ENTERED_BY_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.MERCHANT_ORG.ORG_UNIT","dimensionName":"HEAD_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.MERCHANT_ORG.FULFILLMENT_LOCATION","dimensionName":"MANAGER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.MERCHANT_ORG.STOREFRONT","dimensionName":"MANAGER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
-- People entities
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Role','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.ROLE","objectName":"ROLE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Role','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"ROLE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Skill','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.SKILL","objectName":"SKILL"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Skill','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE_SKILL","objectName":"EMPLOYEE_SKILL"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Skill','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"SKILL"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Certification','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.CERTIFICATION","objectName":"CERTIFICATION"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Certification','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE_CERTIFICATION","objectName":"EMPLOYEE_CERTIFICATION"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Certification','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.ROLE_CERTIFICATION_REQUIREMENT","objectName":"ROLE_CERTIFICATION_REQUIREMENT"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Certification','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"CERTIFICATION"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Responsibility','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.RESPONSIBILITY","objectName":"RESPONSIBILITY"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Behavior','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.BEHAVIOR","objectName":"BEHAVIOR"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Job Description','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.JOB_DESCRIPTION","objectName":"JOB_DESCRIPTION"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Performance Review','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.PERFORMANCE_REVIEW","objectName":"PERFORMANCE_REVIEW"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Performance Review','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"REVIEW"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Extracted Keyword','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.PERFORMANCE_REVIEW_KEYWORD","objectName":"PERFORMANCE_REVIEW_KEYWORD"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Extracted Keyword','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.JOB_DESCRIPTION_KEYWORD","objectName":"JOB_DESCRIPTION_KEYWORD"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Extracted Keyword','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"REVIEW_KEYWORD"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Employee Task','{"refType":"VIEW","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE_TASK_OUTCOME","objectName":"EMPLOYEE_TASK_OUTCOME"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Employee Task','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"ENTITY","subObjectName":"TASK"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Skill Gap','{"refType":"TABLE","fqn":"RETAIL_BON.PEOPLE.ROLE_SKILL_REQUIREMENT","objectName":"ROLE_SKILL_REQUIREMENT"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Skill Gap','{"refType":"COLUMN","fqn":"RETAIL_BON.PEOPLE.EMPLOYEE_PROFILE","dimensionName":"SKILL_GAP_COUNT"}','DESCRIBES','MANUAL');
-- People metrics -> PEOPLE_SV metrics
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Certification Coverage','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"EMPLOYEE","subObjectName":"CERTIFICATION_COVERAGE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Expired Certifications','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"EMPLOYEE_CERT","subObjectName":"EXPIRED_CERTIFICATIONS"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Total Skill Gaps','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"EMPLOYEE","subObjectName":"TOTAL_SKILL_GAPS"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Average Review Rating','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"REVIEW","subObjectName":"AVG_RATING"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Task Incident Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"INCIDENT_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Wrong-Size Return Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"WRONG_SIZE_RETURN_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Damage Return Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"DAMAGE_RETURN_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Pending Return Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"PENDING_RETURN_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Short Receipt Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"SHORT_RECEIPT_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Dispute Loss Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PEOPLE.PEOPLE_SV","subObjectType":"METRIC","entityQualifier":"TASK","subObjectName":"DISPUTE_LOSS_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - People.Dispute Loss Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.FINANCE_PAYMENTS.FINANCE_PAYMENTS_SV","subObjectType":"METRIC","entityQualifier":"CHARGEBACK","subObjectName":"CHARGEBACK_LOSS_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Frontline Headcount','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.MERCHANT_ORG.MERCHANT_ORG_SV","subObjectType":"METRIC","entityQualifier":"EMPLOYEE","subObjectName":"FRONTLINE_HEADCOUNT"}','RELATED_SEMANTIC_VIEW','MANUAL');
