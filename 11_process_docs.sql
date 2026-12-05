-- Process layer: canonical process vocabulary + governance documents rendered to PDF on @GOVERNANCE_DOCS.
-- The canonical tables are the seed vocabulary that keyword extraction (12) maps onto, so IDs stay stable.
USE WAREHOUSE RETAIL_BON_WH;
USE SCHEMA RETAIL_BON.PROCESS;

-- ---------- Governance document registry ----------
INSERT OVERWRITE INTO GOVERNANCE_DOCUMENT VALUES
 (1,'SOP-FUL-001','E-Commerce Order Fulfillment SOP','SOP','Order Fulfillment','1.0','2025-01-01',2,109,'SOP-FUL-001_v1.pdf'),
 (2,'SOP-FUL-001','E-Commerce Order Fulfillment SOP','SOP','Order Fulfillment','2.0','2026-01-01',NULL,109,'SOP-FUL-001_v2.pdf'),
 (3,'WI-FUL-002','Pick and Pack Work Instruction','WORK_INSTRUCTION','Order Fulfillment','1.0','2025-01-01',NULL,110,'WI-FUL-002_v1.pdf'),
 (4,'SLA-FUL-003','Shipping Service Level Policy','SLA','Order Fulfillment','1.0','2025-01-01',NULL,109,'SLA-FUL-003_v1.pdf'),
 (5,'SOP-INB-001','Inbound Receiving and Put-away SOP','SOP','Inbound Receiving','1.0','2025-01-01',NULL,110,'SOP-INB-001_v1.pdf'),
 (6,'POL-INB-002','Supplier Delivery Compliance Policy','POLICY','Inbound Receiving','1.0','2025-03-01',NULL,101,'POL-INB-002_v1.pdf'),
 (7,'SOP-RET-001','Returns Inspection SOP','SOP','Reverse Logistics','1.0','2025-01-01',NULL,118,'SOP-RET-001_v1.pdf'),
 (8,'STD-RET-002','Return Grading Standard','STANDARD','Reverse Logistics','1.0','2025-02-01',NULL,118,'STD-RET-002_v1.pdf'),
 (9,'POL-REF-001','Refund Authority Policy','POLICY','Refund Approval','1.0','2025-01-01',NULL,117,'POL-REF-001_v1.pdf'),
 (10,'SOP-CBK-001','Chargeback Dispute Handling SOP','SOP','Chargeback Disputes','1.0','2025-01-01',NULL,114,'SOP-CBK-001_v1.pdf'),
 (11,'POL-PUR-001','Purchasing Policy','POLICY','Procure to Receive','1.0','2025-01-01',NULL,101,'POL-PUR-001_v1.pdf'),
 (12,'SLA-PUR-002','Purchase Order Lead-Time SLA','SLA','Procure to Receive','1.0','2025-01-01',NULL,101,'SLA-PUR-002_v1.pdf'),
 (13,'STD-PDM-001','Product Data Standard','STANDARD','Product Data Onboarding','1.0','2025-01-01',NULL,102,'STD-PDM-001_v1.pdf'),
 (14,'WI-PDM-002','Product Attribute Entry Work Instruction','WORK_INSTRUCTION','Product Data Onboarding','1.0','2025-04-01',NULL,102,'WI-PDM-002_v1.pdf'),
 (15,'POL-PRM-001','Promotion Approval Policy','POLICY','Promotion Management','1.0','2025-01-01',NULL,105,'POL-PRM-001_v1.pdf'),
 (16,'POL-WFC-001','Workforce Certification Policy','POLICY','Workforce','1.0','2025-01-01',NULL,109,'POL-WFC-001_v1.pdf'),
 (17,'SOP-INV-001','Cycle Count Procedure','SOP','Inbound Receiving','1.0','2025-01-01',NULL,110,'SOP-INV-001_v1.pdf'),
 (18,'POL-CS-001','Customer Returns and Exchanges Policy','POLICY','Reverse Logistics','1.0','2025-01-01',NULL,117,'POL-CS-001_v1.pdf'),
 (19,'STD-PCK-001','Fragile Goods Packing Standard','STANDARD','Order Fulfillment','1.0','2025-01-01',NULL,110,'STD-PCK-001_v1.pdf'),
 (20,'SOP-DMD-001','Demand Planning SOP','SOP','Procure to Receive','1.0','2025-01-01',NULL,109,'SOP-DMD-001_v1.pdf');

-- ---------- Processes ----------
INSERT OVERWRITE INTO PROCESS VALUES
 (1,'E-Commerce Order Fulfillment','Order Fulfillment',109,2),
 (2,'Inbound Receiving and Put-away','Inbound Receiving',110,5),
 (3,'Reverse Logistics and Returns','Reverse Logistics',118,7),
 (4,'Refund Approval','Refund Approval',117,9),
 (5,'Chargeback Dispute Handling','Chargeback Disputes',114,10),
 (6,'Procure to Receive','Procure to Receive',101,11),
 (7,'Product Data Onboarding','Product Data Onboarding',102,13),
 (8,'Promotion Management','Promotion Management',105,15);

-- ---------- Activities (role = PEOPLE.ROLE, responsibility = PEOPLE.RESPONSIBILITY) ----------
INSERT OVERWRITE INTO ACTIVITY VALUES
 (101,1,'Capture Order',1,NULL,NULL,'E-COMMERCE',0,1),
 (102,1,'Capture Payment',2,NULL,NULL,'PAYMENT GATEWAY',1,1),
 (103,1,'Pick Items',3,203,1,'WMS',12,3),
 (104,1,'Verify Size and SKU',4,204,3,'WMS',12,1),
 (105,1,'Pack Order',5,204,2,'WMS',12,3),
 (106,1,'Hand Off to Carrier',6,202,4,'WMS',24,4),
 (201,2,'Schedule Supplier Delivery',1,103,14,'ERP',48,6),
 (202,2,'Receive Inbound Freight',2,205,5,'WMS',24,5),
 (203,2,'Count and Inspect Receipt',3,205,5,'WMS',24,5),
 (204,2,'Put Away Stock',4,205,6,'WMS',24,5),
 (205,2,'Cycle Count Inventory',5,207,7,'WMS',168,17),
 (301,3,'Authorize Return',1,120,24,'E-COMMERCE',24,18),
 (302,3,'Inspect Return',2,206,8,'WMS',48,7),
 (303,3,'Grade Returned Item',3,206,9,'WMS',48,8),
 (304,3,'Restock Returned Item',4,206,10,'WMS',72,7),
 (401,4,'Request Refund',1,120,24,'E-COMMERCE',24,9),
 (402,4,'Approve Refund',2,119,21,'ERP',24,9),
 (403,4,'Second Approval',3,118,21,'ERP',24,9),
 (404,4,'Issue Refund',4,NULL,NULL,'PAYMENT GATEWAY',24,9),
 (501,5,'Receive Chargeback',1,115,22,'PAYMENT GATEWAY',24,10),
 (502,5,'Assemble Dispute Evidence',2,115,22,'PAYMENT GATEWAY',120,10),
 (503,5,'Submit Dispute',3,115,22,'PAYMENT GATEWAY',168,10),
 (601,6,'Plan Demand',1,111,20,'ERP',168,20),
 (602,6,'Raise Purchase Order',2,103,14,'ERP',48,11),
 (603,6,'Confirm Supplier Delivery',3,103,14,'ERP',48,12),
 (701,7,'Receive Manufacturer Feed',1,104,18,'E-COMMERCE',48,13),
 (702,7,'Enter Product Attributes',2,104,18,'E-COMMERCE',48,14),
 (703,7,'Steward Review of Attributes',3,102,18,'E-COMMERCE',72,13),
 (704,7,'Publish Product',4,104,18,'E-COMMERCE',24,13),
 (801,8,'Plan Promotion',1,104,17,'E-COMMERCE',168,15),
 (802,8,'Approve Promotion',2,106,17,'E-COMMERCE',72,15),
 (803,8,'Launch Promotion',3,107,17,'E-COMMERCE',24,15);

-- ---------- Dependencies (sequential within a process + cross-process) ----------
INSERT OVERWRITE INTO ACTIVITY_DEPENDENCY
SELECT a.ACTIVITY_ID, b.ACTIVITY_ID, 'SEQUENCE'
FROM ACTIVITY a JOIN ACTIVITY b ON b.PROCESS_ID = a.PROCESS_ID AND b.SEQUENCE_NO = a.SEQUENCE_NO - 1
UNION ALL
SELECT column1, column2, 'CROSS_PROCESS' FROM VALUES
 (103,204),(202,602),(201,602),(302,106),(401,303),(101,704),(801,704),(603,201),(102,101);

-- ---------- Preconditions ----------
INSERT OVERWRITE INTO PRECONDITION VALUES
 (1,103,'Payment Captured','PAYMENT_STATUS = CAPTURED before picking',1),
 (2,103,'Item In Stock','AVAILABLE_QTY > 0 at the fulfillment location',1),
 (3,105,'Size Verified','Size and SKU verified at the pack station (SOP-FUL-001 v1 only)',1),
 (4,202,'PO Confirmed','Purchase order confirmed by the supplier before receipt',5),
 (5,304,'Quality Inspection Passed','Returned item graded resellable before restock',8),
 (6,404,'Second Approval Present','Refunds above 150 (USD or EUR) carry a second approver',9),
 (7,704,'Attribute Source Verified','Manually entered attributes reviewed by a product data steward',13),
 (8,503,'Evidence Complete','Proof of delivery and transaction evidence attached',10);

-- ---------- Controls ----------
INSERT OVERWRITE INTO CONTROL VALUES
 (1,103,'Apparel Sizing Certification Check','CERTIFICATION_REQUIRED',1,16,'2025-01-01',NULL),
 (2,104,'Size Verification Check','QUALITY_CHECK',NULL,1,'2025-01-01','2026-01-01'),
 (3,105,'Fragile Goods Packing Certification Check','CERTIFICATION_REQUIRED',7,19,'2025-01-01',NULL),
 (4,202,'Receiving Certification Check','CERTIFICATION_REQUIRED',3,5,'2025-01-01',NULL),
 (5,203,'Receipt Quantity Check','QUALITY_CHECK',NULL,5,'2025-01-01',NULL),
 (6,302,'Return Grading Certification Check','CERTIFICATION_REQUIRED',5,7,'2025-01-01',NULL),
 (7,403,'Refund Dual Approval','DUAL_APPROVAL',10,9,'2025-01-01',NULL),
 (8,402,'Refund Authority Certification Check','CERTIFICATION_REQUIRED',10,9,'2025-01-01',NULL),
 (9,502,'Dispute Specialist Certification Check','CERTIFICATION_REQUIRED',9,10,'2025-01-01',NULL),
 (10,703,'Product Data Steward Review','QUALITY_CHECK',12,13,'2025-01-01',NULL),
 (11,603,'Supplier Lead-Time Validation','SYSTEM_VALIDATION',NULL,12,'2025-01-01',NULL),
 (12,802,'Promotion Dual Approval','DUAL_APPROVAL',NULL,15,'2025-01-01',NULL);

-- ---------- Failure modes ----------
INSERT OVERWRITE INTO FAILURE_MODE VALUES
 (1,103,'Wrong Size Shipped','ORDER_RETURN.RETURN_REASON = WRONG_SIZE on an Apparel line','HIGH'),
 (2,105,'Damaged in Transit','ORDER_RETURN.RETURN_REASON = DAMAGED','MEDIUM'),
 (3,302,'Return Backlog','ORDER_RETURN.RETURN_STATUS = PENDING','MEDIUM'),
 (4,203,'Short Receipt','PURCHASE_ORDER_LINE.RECEIVED_QTY < ORDERED_QTY','HIGH'),
 (5,603,'Late Supplier Delivery','PURCHASE_ORDER.ACTUAL_RECEIPT_DATE > EXPECTED_RECEIPT_DATE','HIGH'),
 (6,403,'Refund Without Dual Approval','REFUND_AMOUNT > 150 and SECOND_APPROVER_EMPLOYEE_ID is null','HIGH'),
 (7,702,'Attribute Not As Described','ORDER_RETURN.RETURN_REASON = NOT_AS_DESCRIBED','MEDIUM'),
 (8,503,'Dispute Lost','CHARGEBACK.DISPUTE_OUTCOME = LOST','MEDIUM'),
 (9,106,'Late Delivery','SHIPMENT.IS_ON_TIME = FALSE','MEDIUM'),
 (10,103,'Stockout Blocked Pick','INVENTORY_SNAPSHOT.IS_STOCKOUT for the picked SKU at the location','HIGH');

-- ---------- Render governance documents to PDF ----------
CREATE OR REPLACE PROCEDURE RENDER_GOVERNANCE_DOCS()
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python','reportlab')
HANDLER = 'run'
AS
$$
import io
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer

def rows(session, sql):
    return [r.as_dict() for r in session.sql(sql).collect()]

def run(session):
    S = 'RETAIL_BON.PROCESS'
    docs = rows(session, f"""SELECT d.*, r.ROLE_NAME OWNER_ROLE, p.PROCESS_ID, p.PROCESS_NAME
        FROM {S}.GOVERNANCE_DOCUMENT d LEFT JOIN RETAIL_BON.PEOPLE.ROLE r ON r.ROLE_ID = d.OWNER_ROLE_ID
        LEFT JOIN {S}.PROCESS p ON p.PROCESS_AREA = d.PROCESS_AREA ORDER BY d.DOC_ID""")
    acts = rows(session, f"""SELECT a.*, r.ROLE_NAME, rs.RESPONSIBILITY_NAME FROM {S}.ACTIVITY a
        LEFT JOIN RETAIL_BON.PEOPLE.ROLE r ON r.ROLE_ID = a.PERFORMED_BY_ROLE_ID
        LEFT JOIN RETAIL_BON.PEOPLE.RESPONSIBILITY rs ON rs.RESPONSIBILITY_ID = a.RESPONSIBILITY_ID ORDER BY a.PROCESS_ID, a.SEQUENCE_NO""")
    pres = rows(session, f"SELECT * FROM {S}.PRECONDITION")
    ctls = rows(session, f"""SELECT c.*, ce.CERTIFICATION_NAME FROM {S}.CONTROL c
        LEFT JOIN RETAIL_BON.PEOPLE.CERTIFICATION ce ON ce.CERTIFICATION_ID = c.REQUIRED_CERTIFICATION_ID""")
    fms = rows(session, f"SELECT * FROM {S}.FAILURE_MODE")
    certreq = rows(session, """SELECT r.ROLE_NAME, c.CERTIFICATION_NAME, q.IS_MANDATORY FROM RETAIL_BON.PEOPLE.ROLE_CERTIFICATION_REQUIREMENT q
        JOIN RETAIL_BON.PEOPLE.ROLE r ON r.ROLE_ID = q.ROLE_ID JOIN RETAIL_BON.PEOPLE.CERTIFICATION c ON c.CERTIFICATION_ID = q.CERTIFICATION_ID ORDER BY 1,2""")
    st = getSampleStyleSheet()
    written = 0
    for d in docs:
        eff = str(d['EFFECTIVE_DATE'])
        v2 = d['DOC_CODE'] == 'SOP-FUL-001' and d['VERSION'] == '2.0'
        pid = d['PROCESS_ID']
        A = [a for a in acts if a['PROCESS_ID'] == pid]
        ids = {a['ACTIVITY_ID'] for a in A}
        def in_force(c):
            return str(c['EFFECTIVE_FROM']) <= eff and (c['RETIRED_ON'] is None or str(c['RETIRED_ON']) > eff)
        C = [c for c in ctls if c['ACTIVITY_ID'] in ids and in_force(c)]
        P = [p for p in pres if p['ACTIVITY_ID'] in ids and not (v2 and p['PRECONDITION_ID'] == 3)]
        F = [f for f in fms if f['ACTIVITY_ID'] in ids]
        if v2:
            A = [a for a in A if a['ACTIVITY_ID'] != 104]
        story = [Paragraph(f"{d['TITLE']}", st['Title']),
                 Paragraph(f"Document {d['DOC_CODE']} | Type: {d['DOC_TYPE']} | Version {d['VERSION']} | Effective {eff} | Owner: {d['OWNER_ROLE']}", st['Normal']),
                 Spacer(1, 10),
                 Paragraph("1. Purpose and scope", st['Heading2']),
                 Paragraph(f"This {d['DOC_TYPE'].lower().replace('_',' ')} governs the {d['PROCESS_NAME'] or d['PROCESS_AREA']} process for all Retail BON merchants and fulfillment locations. It applies to every employee performing the steps below. Employees are referred to by role only.", st['Normal'])]
        if d['DOC_CODE'] == 'POL-WFC-001':
            story.append(Paragraph("2. Mandatory certifications by role", st['Heading2']))
            for r in certreq:
                story.append(Paragraph(f"- {r['ROLE_NAME']}: {r['CERTIFICATION_NAME']} ({'mandatory' if r['IS_MANDATORY'] else 'recommended'}).", st['Normal']))
            story.append(Paragraph("An employee without an active mandatory certification must not perform the activity the certification controls. Expired certifications must be renewed before the expiry date.", st['Normal']))
        elif A:
            story.append(Paragraph("2. Procedure", st['Heading2']))
            for n, a in enumerate(A, 1):
                who = a['ROLE_NAME'] or 'the system'
                sla = f" within {a['SLA_HOURS']} hours" if a['SLA_HOURS'] else ''
                resp = f" (responsibility: {a['RESPONSIBILITY_NAME']})" if a['RESPONSIBILITY_NAME'] else ''
                story.append(Paragraph(f"Step {n}. {a['ACTIVITY_NAME']}: performed by {who} in the {a['EXECUTING_SYSTEM']}{sla}{resp}.", st['Normal']))
            if P:
                story.append(Paragraph("3. Preconditions", st['Heading2']))
                for p in P:
                    story.append(Paragraph(f"- {p['PRECONDITION_NAME']}: {p['CHECK_RULE']}.", st['Normal']))
            if C:
                story.append(Paragraph("4. Controls", st['Heading2']))
                for c in C:
                    cert = f" The performing employee must hold an active {c['CERTIFICATION_NAME']}." if c['CERTIFICATION_NAME'] else ''
                    story.append(Paragraph(f"- {c['CONTROL_NAME']} ({c['CONTROL_TYPE'].replace('_',' ').lower()}).{cert}", st['Normal']))
            if F:
                story.append(Paragraph("5. Known failure modes and detection", st['Heading2']))
                for f in F:
                    story.append(Paragraph(f"- {f['FAILURE_MODE_NAME']} (severity {f['SEVERITY']}): detected when {f['DETECTION_SIGNAL']}.", st['Normal']))
        story.append(Paragraph("6. Revision history", st['Heading2']))
        if v2:
            story.append(Paragraph("Version 2.0 (2026-01-01): the Verify Size and SKU step and the Size Verification Check at the pack station were removed to reduce pack time. Pickers remain responsible for picking the correct size.", st['Normal']))
            story.append(Paragraph("Version 1.0 (2025-01-01): initial release.", st['Normal']))
        else:
            story.append(Paragraph(f"Version {d['VERSION']} ({eff}): initial release.", st['Normal']))
        buf = io.BytesIO()
        SimpleDocTemplate(buf, pagesize=letter).build(story)
        buf.seek(0)
        session.file.put_stream(buf, f"@{S}.GOVERNANCE_DOCS/{d['FILE_PATH']}", auto_compress=False, overwrite=True)
        written += 1
    return f"{written} documents written"
$$;

CALL RENDER_GOVERNANCE_DOCS();
ALTER STAGE GOVERNANCE_DOCS REFRESH;
