-- Process layer ontology: new 'Retail BON - Process' domain, nodes, relationships to People and retail data, representations.
-- Run after 13 and 03 (PROCESS_SV). Each SELECT is a separate ontology write; run top to bottom in ONE session
-- (the approve step uses the CURRENT_SESSION filter). Non-CUSTOM edges pass '' as label: NULL labels fail in this account.

-- ---------- Domain ----------
SELECT SYSTEM$CREATE_ONTOLOGY_DOMAIN('Retail BON - Process',
  'Process layer for Retail BON: governance documents (SOPs, policies, standards), the processes and activities they define, controls, preconditions and failure modes, and the executions and incidents that connect process to People and retail data for root-cause analysis.');

-- ---------- Entity nodes ----------
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Governance Document","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A versioned SOP, policy, standard, SLA or work instruction (for example SOP-FUL-001 E-Commerce Order Fulfillment SOP) stored as a PDF. A Governance Document governs a Business Process and defines its Process Activities, Controls, Preconditions and Failure Modes. Each version has an effective date; a new version supersedes the old one, so the version in force on a date decides which Controls applied. Document Keywords are extracted from it with AI.",
 "synonyms":["SOP","policy","standard operating procedure","work instruction","governance doc"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Business Process","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"An end-to-end way of working governed by a Governance Document and owned by a Role: E-Commerce Order Fulfillment, Inbound Receiving and Put-away, Reverse Logistics and Returns, Refund Approval, Chargeback Dispute Handling, Procure to Receive, Product Data Onboarding and Promotion Management. A Business Process is made of Process Activities.",
 "synonyms":["process","workflow","value stream"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Process Activity","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"One step of a Business Process, performed by a Role in an Executing System within an SLA, for example Pick Items, Verify Size and SKU, Inspect Return, Approve Refund, Second Approval or Enter Product Attributes. Activities depend on earlier activities (including activities in other processes), require Preconditions, are checked by Controls and can fail in a Failure Mode. Each run of an activity is an Activity Execution.",
 "synonyms":["activity","process step","procedure step","task step"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Precondition","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A condition that must hold before a Process Activity runs, for example Payment Captured and Item In Stock before Pick Items, Second Approval Present before Issue Refund, or Attribute Source Verified before Publish Product. Defined in a Governance Document.",
 "synonyms":["prerequisite","entry criterion","gate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Control","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A check on a Process Activity that prevents a Failure Mode: CERTIFICATION_REQUIRED (the performer must hold a Certification), QUALITY_CHECK, DUAL_APPROVAL or SYSTEM_VALIDATION. A Control is in force from its effective date until it is retired by a new Governance Document version. A retired or skipped Control is a process root cause.",
 "synonyms":["process control","check","internal control","guardrail"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Failure Mode","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A known way a Process Activity fails, with a severity and the retail data signal that detects it: Wrong Size Shipped (Apparel WRONG_SIZE Order Return), Damaged in Transit, Return Backlog, Short Receipt, Late Supplier Delivery, Refund Without Dual Approval, Attribute Not As Described (NOT_AS_DESCRIBED Order Return), Dispute Lost, Late Delivery and Stockout Blocked Pick. Each detected occurrence is a Process Incident.",
 "synonyms":["failure type","defect type","issue type"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Executing System","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"The Technology layer system a Process Activity runs in: E-COMMERCE platform, WMS (warehouse management), ERP or PAYMENT GATEWAY. Links process steps to the systems that record their data.",
 "synonyms":["system","application","platform"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Document Keyword","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A keyword extracted by AI (AI_PARSE_DOCUMENT then AI_COMPLETE) from a Governance Document section, typed as PROCESS, ACTIVITY, PRECONDITION, CONTROL, FAILURE_MODE, ROLE, CERTIFICATION, RESPONSIBILITY, SYSTEM or SLA and mapped to the canonical Process Activity, Control, Precondition, Failure Mode, Role, Certification or Responsibility. Comparing keywords across document versions shows which steps and controls a revision removed.",
 "synonyms":["SOP keyword","policy keyword","extracted process term"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Activity Execution","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"One run of a Process Activity: the Employee who performed it, the retail record it acted on (Shipment, Order Return, Purchase Order, Refund, Chargeback or Product attribute), the date, the Governance Document version in force and whether the performer held the Certification the activity requires. It is the join between Process, People (Employee Task) and retail data.",
 "synonyms":["activity run","work performed","process execution"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Process Incident","domainName":"Retail BON - Process","itemKind":"ENTITY","sourceType":"MANUAL",
 "description":"A detected occurrence of a Failure Mode on an Activity Execution, with the responsible Employee (for refunds, the first approver), the SOP version in force, whether the responsible Employee was certified and the Primary Root Cause.",
 "synonyms":["process failure","process issue","defect","incident"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Primary Root Cause","domainName":"Retail BON - Process","itemKind":"TERM","sourceType":"MANUAL",
 "description":"The layer that explains a Process Incident: PROCESS (a Control retired by a new Governance Document version or a dual approval skipped), PEOPLE (the performer lacked the required Certification, a Skill Gap), DATA (product attributes entered manually or from the manufacturer feed) or UPSTREAM (late or short supplier delivery). Combined causes such as PROCESS + PEOPLE are recorded when both apply.",
 "synonyms":["root cause","cause","RCA category"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Upstream Impact Chain","domainName":"Retail BON - Process","itemKind":"TERM","sourceType":"MANUAL",
 "description":"The cross-process path from a late or short Purchase Order (Procure to Receive) to a stockout of the same product at the destination Fulfillment Location (Inbound Receiving) to late customer Shipments from that location within 30 days (Order Fulfillment). Used to trace stockouts and late deliveries back to a Supplier and the Buyer who raised the PO.",
 "synonyms":["process lineage","upstream lineage","cross-process impact"]}');
-- named instances that carry the root-cause stories
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Size Verification Check","domainName":"Retail BON - Process","itemKind":"TERM","sourceType":"MANUAL",
 "description":"The QUALITY_CHECK Control on the Verify Size and SKU Process Activity of E-Commerce Order Fulfillment, defined in SOP-FUL-001 v1.0. It was retired on 2026-01-01 when SOP-FUL-001 v2.0 removed the step; afterwards Wrong Size Shipped incidents by Pickers without the Apparel Sizing Certification reach customers and raise the Wrong-Size Return Rate.",
 "synonyms":["size check","verify size and SKU","pack station size check"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Refund Dual Approval","domainName":"Retail BON - Process","itemKind":"TERM","sourceType":"MANUAL",
 "description":"The DUAL_APPROVAL Control in POL-REF-001 Refund Authority Policy: a Refund above 150 (USD or EUR) needs a second approver (Customer Service Manager) after the first Refund Approver. Missing second approvals are Refund Without Dual Approval incidents, concentrated on first approvers without the Refund Authority Level 2 Certification.",
 "synonyms":["second approval","four-eyes approval","refund dual control"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Product Data Steward Review","domainName":"Retail BON - Process","itemKind":"TERM","sourceType":"MANUAL",
 "description":"The QUALITY_CHECK Control in STD-PDM-001 Product Data Standard: manually entered Product attributes must be reviewed by a holder of the Product Data Steward Certification before the Product is published. Manual attributes, especially those entered by Merchandisers without the certification, drive Attribute Not As Described incidents and NOT_AS_DESCRIBED Order Returns.",
 "synonyms":["steward review","attribute review","product data review"]}');

-- ---------- Metric nodes ----------
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Execution Incident Rate","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Activity Executions that raised a Process Incident. Rises when a Control is retired or skipped and when performers lack the required Certification.",
 "formula":"AVG(INCIDENT_FLAG)","formulaSource":"RETAIL_BON.PROCESS.ACTIVITY_EXECUTION","synonyms":["process failure rate","activity failure rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Certified Execution Rate","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Activity Executions that require a Certification and were performed by an Employee holding it on the execution date. Low values raise the Execution Incident Rate.",
 "formula":"AVG(PERFORMER_CERTIFIED)","formulaSource":"RETAIL_BON.PROCESS.ACTIVITY_EXECUTION","synonyms":["certified work share"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Process Incident Count","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Number of Process Incidents, sliceable by Failure Mode, Business Process, SOP version and Primary Root Cause.",
 "formula":"COUNT(INCIDENT_ID)","formulaSource":"RETAIL_BON.PROCESS.PROCESS_INCIDENT","synonyms":["number of incidents","process failures"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Uncertified Incident Share","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Process Incidents where the responsible Employee lacked the Certification the activity requires. A high share points to a PEOPLE root cause.",
 "formula":"AVG(IFF(RESPONSIBLE_CERTIFIED = 0, 1, 0))","formulaSource":"RETAIL_BON.PROCESS.PROCESS_INCIDENT","synonyms":["uncertified share of incidents"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Dual Approval Missing Rate","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Share of Refunds above 150 issued without the second approver required by the Refund Dual Approval Control. Measures compliance with POL-REF-001.",
 "formula":"SUM(IFF(REFUND_AMOUNT > 150 AND SECOND_APPROVER_EMPLOYEE_ID IS NULL, 1, 0)) / SUM(IFF(REFUND_AMOUNT > 150, 1, 0))","formulaSource":"RETAIL_BON.FINANCE_PAYMENTS.REFUND","synonyms":["dual approval breach rate","missing second approval rate"]}');
SELECT SYSTEM$DRAFT_ONTOLOGY_TERM('{"name":"Impacted Late Shipments","domainName":"Retail BON - Process","itemKind":"METRIC","sourceType":"MANUAL",
 "description":"Late customer Shipments from a Fulfillment Location within 30 days of a stockout that followed a late or short Purchase Order, summed along the Upstream Impact Chain. Attributes On-Time Delivery Rate losses to Suppliers.",
 "formula":"SUM(IMPACTED_LATE_SHIPMENTS)","formulaSource":"RETAIL_BON.PROCESS.ACTIVITY_LINEAGE","synonyms":["supplier-driven late shipments"]}');

-- ---------- Approve the new nodes ----------
SELECT SYSTEM$APPROVE_ALL_ONTOLOGY_TERMS('[]', 'ACTIVE', '{"sessionId":"CURRENT_SESSION"}');

-- ---------- Relationships (direct ACTIVE) ----------
-- inside the Process domain
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Governance Document','Retail BON - Process.Business Process','CUSTOM','governs','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Governance Document','Retail BON - Process.Process Activity','CUSTOM','defines','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Governance Document','Retail BON - Process.Control','CUSTOM','defines','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Governance Document','Retail BON - Process.Document Keyword','HAS_PART','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Business Process','Retail BON - Process.Process Activity','HAS_PART','','MANUAL');
-- (activity-to-activity dependencies live in PROCESS.ACTIVITY_DEPENDENCY; self-referencing edges are not allowed)
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Activity','Retail BON - Process.Precondition','CUSTOM','requires','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Activity','Retail BON - Process.Executing System','CUSTOM','runs in','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Control','Retail BON - Process.Process Activity','CUSTOM','checks','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Control','Retail BON - Process.Failure Mode','CUSTOM','prevents','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Failure Mode','Retail BON - Process.Process Activity','CUSTOM','occurs in','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Process.Process Activity','CUSTOM','executes','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Process.Governance Document','CUSTOM','governed by version','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Incident','Retail BON - Process.Failure Mode','CUSTOM','is an occurrence of','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Incident','Retail BON - Process.Activity Execution','CUSTOM','raised on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Incident','Retail BON - Process.Primary Root Cause','CUSTOM','attributed to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - Process.Process Activity','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - Process.Control','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - Process.Precondition','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - Process.Failure Mode','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Size Verification Check','Retail BON - Process.Control','CUSTOM','instance of','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Refund Dual Approval','Retail BON - Process.Control','CUSTOM','instance of','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Product Data Steward Review','Retail BON - Process.Control','CUSTOM','instance of','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Process.Upstream Impact Chain','RELATED_TO','','MANUAL');
-- Process <-> People
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Activity','Retail BON - People.Role','CUSTOM','performed by role','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Activity','Retail BON - People.Responsibility','CUSTOM','realizes','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Control','Retail BON - People.Certification','CUSTOM','requires certification','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Business Process','Retail BON - People.Role','CUSTOM','owned by role','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Merchant & Organization.Employee','Retail BON - Process.Activity Execution','CUSTOM','performs','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - People.Employee Task','Retail BON - Process.Activity Execution','CUSTOM','is recorded as','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Incident','Retail BON - Merchant & Organization.Employee','CUSTOM','responsible employee','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Primary Root Cause','Retail BON - People.Skill Gap','RELATED_TO','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - People.Role','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - People.Certification','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Document Keyword','Retail BON - People.Responsibility','CUSTOM','maps to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Size Verification Check','Retail BON - People.Wrong-Size Return Rate','CUSTOM','lowers','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Certified Execution Rate','Retail BON - People.Certification Coverage','RELATED_TO','','MANUAL');
-- Process <-> retail data
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Orders & Supply Chain.Shipment','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Orders & Supply Chain.Order Return','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Orders & Supply Chain.Purchase Order','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Finance & Payments.Refund','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Finance & Payments.Chargeback','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Activity Execution','Retail BON - Product & Master Data.Product','CUSTOM','acts on','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Failure Mode','Retail BON - Orders & Supply Chain.Order Return','CUSTOM','detected in','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Failure Mode','Retail BON - Orders & Supply Chain.Return Rate','CUSTOM','raises','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Failure Mode','Retail BON - Offers, Pricing & Inventory.Stockout Rate','CUSTOM','raises','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Failure Mode','Retail BON - Orders & Supply Chain.On-Time Delivery Rate','CUSTOM','lowers','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Refund Dual Approval','Retail BON - Finance & Payments.Refund','CUSTOM','controls','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Product Data Steward Review','Retail BON - Product & Master Data.Product','CUSTOM','reviews attributes of','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Upstream Impact Chain','Retail BON - Orders & Supply Chain.Purchase Order','CUSTOM','starts at','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Upstream Impact Chain','Retail BON - Orders & Supply Chain.Supplier','CUSTOM','traces to','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Upstream Impact Chain','Retail BON - Offers, Pricing & Inventory.Stockout Rate','CUSTOM','explains','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Upstream Impact Chain','Retail BON - Orders & Supply Chain.Shipment','CUSTOM','ends at','MANUAL');
-- metric links
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Execution Incident Rate','Retail BON - Process.Activity Execution','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Certified Execution Rate','Retail BON - Process.Activity Execution','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Process Incident Count','Retail BON - Process.Process Incident','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Uncertified Incident Share','Retail BON - Process.Process Incident','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Dual Approval Missing Rate','Retail BON - Process.Refund Dual Approval','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Impacted Late Shipments','Retail BON - Process.Upstream Impact Chain','MEASURES','','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Certified Execution Rate','Retail BON - Process.Execution Incident Rate','CUSTOM','lowers','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP('Retail BON - Process.Impacted Late Shipments','Retail BON - Orders & Supply Chain.On-Time Delivery Rate','CUSTOM','lowers','MANUAL');

-- ---------- Representations (Snowflake objects) ----------
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Governance Document','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.GOVERNANCE_DOCUMENT","objectName":"GOVERNANCE_DOCUMENT"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Governance Document','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.DOCUMENT_PARSED","objectName":"DOCUMENT_PARSED"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Governance Document','{"refType":"VIEW","fqn":"RETAIL_BON.PROCESS.DOCUMENT_VERSION_WINDOW","objectName":"DOCUMENT_VERSION_WINDOW"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Governance Document','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"DOCUMENT"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Business Process','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.PROCESS","objectName":"PROCESS"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Business Process','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"PROCESS"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Activity','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.ACTIVITY","objectName":"ACTIVITY"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Activity','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.ACTIVITY_DEPENDENCY","objectName":"ACTIVITY_DEPENDENCY"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Activity','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"ACTIVITY"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Precondition','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.PRECONDITION","objectName":"PRECONDITION"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Control','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.CONTROL","objectName":"CONTROL"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Control','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"CONTROL"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Failure Mode','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.FAILURE_MODE","objectName":"FAILURE_MODE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Failure Mode','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"FAILURE_MODE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Executing System','{"refType":"COLUMN","fqn":"RETAIL_BON.PROCESS.ACTIVITY","dimensionName":"EXECUTING_SYSTEM"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Document Keyword','{"refType":"TABLE","fqn":"RETAIL_BON.PROCESS.DOCUMENT_KEYWORD","objectName":"DOCUMENT_KEYWORD"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Document Keyword','{"refType":"VIEW","fqn":"RETAIL_BON.PROCESS.DOCUMENT_ENTITY_COVERAGE","objectName":"DOCUMENT_ENTITY_COVERAGE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Document Keyword','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"DOC_KEYWORD"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Activity Execution','{"refType":"VIEW","fqn":"RETAIL_BON.PROCESS.ACTIVITY_EXECUTION","objectName":"ACTIVITY_EXECUTION"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Activity Execution','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"EXECUTION"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Incident','{"refType":"VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_INCIDENT","objectName":"PROCESS_INCIDENT"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Incident','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"INCIDENT"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Primary Root Cause','{"refType":"COLUMN","fqn":"RETAIL_BON.PROCESS.PROCESS_INCIDENT","dimensionName":"PRIMARY_ROOT_CAUSE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Upstream Impact Chain','{"refType":"VIEW","fqn":"RETAIL_BON.PROCESS.ACTIVITY_LINEAGE","objectName":"ACTIVITY_LINEAGE"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Upstream Impact Chain','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"ENTITY","subObjectName":"LINEAGE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Refund Dual Approval','{"refType":"COLUMN","fqn":"RETAIL_BON.FINANCE_PAYMENTS.REFUND","dimensionName":"SECOND_APPROVER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Merchant & Organization.Employee','{"refType":"COLUMN","fqn":"RETAIL_BON.FINANCE_PAYMENTS.REFUND","dimensionName":"SECOND_APPROVER_EMPLOYEE_ID"}','DESCRIBES','MANUAL');
-- metrics -> semantic view metrics
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Execution Incident Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"METRIC","entityQualifier":"EXECUTION","subObjectName":"EXECUTION_INCIDENT_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Certified Execution Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"METRIC","entityQualifier":"EXECUTION","subObjectName":"CERTIFIED_EXECUTION_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Process Incident Count','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"METRIC","entityQualifier":"INCIDENT","subObjectName":"INCIDENT_COUNT"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Uncertified Incident Share','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"METRIC","entityQualifier":"INCIDENT","subObjectName":"UNCERTIFIED_INCIDENT_SHARE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Dual Approval Missing Rate','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.FINANCE_PAYMENTS.FINANCE_PAYMENTS_SV","subObjectType":"METRIC","entityQualifier":"REFUND","subObjectName":"DUAL_APPROVAL_MISSING_RATE"}','RELATED_SEMANTIC_VIEW','MANUAL');
SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION('Retail BON - Process.Impacted Late Shipments','{"refType":"SEMANTIC_VIEW","fqn":"RETAIL_BON.PROCESS.PROCESS_SV","subObjectType":"METRIC","entityQualifier":"LINEAGE","subObjectName":"TOTAL_IMPACTED_LATE_SHIPMENTS"}','RELATED_SEMANTIC_VIEW','MANUAL');
