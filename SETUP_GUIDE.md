# Retail BON: build from scratch

This guide rebuilds the whole Retail BON demo in a new Snowflake account:
- the data in 8 domain schemas;
- 8 semantic views;
- the Business Ontology, with 8 domains and about 92 nodes;
- 20 governance PDFs and the keywords extracted from them;
- two Cortex Agents;
- the demo deck.

A full run takes about 30 to 45 minutes. Most of that is the AI extraction steps.

## 1. What you get

| Layer | Objects |
|---|---|
| Data | `RETAIL_BON` database with these schemas:<br>• `PRODUCT_MDM`, `OFFERS_PRICING_INVENTORY`, `MERCHANT_ORG`, `CUSTOMER_PERSONALIZATION`, `ORDERS_SUPPLY_CHAIN`, `FINANCE_PAYMENTS` (synthetic D2C retail data, Jan 2025 to Oct 2026, NA in USD and EU in EUR)<br>• `PEOPLE`: about 570 employees, roles, skills, certifications and reviews. No names or PII.<br>• `PROCESS`: governance documents, processes, activities, controls and failure modes, executions and incidents |
| Semantic views | One per schema: `PRODUCT_SV`, `OFFERS_PRICING_INVENTORY_SV`, `MERCHANT_ORG_SV`, `CUSTOMER_PERSONALIZATION_SV`, `ORDERS_SUPPLY_CHAIN_SV`, `FINANCE_PAYMENTS_SV`, `PEOPLE_SV`, `PROCESS_SV` |
| Ontology | 8 domains named `Retail BON - …`:<br>• 6 retail domains: 50 nodes, 63 relationships<br>• People: 20 nodes<br>• Process: 21 nodes, 60 edges<br>Each node is linked to tables, columns and semantic view metrics. |
| Documents | 20 PDFs on `@RETAIL_BON.PROCESS.GOVERNANCE_DOCS`, parsed with `AI_PARSE_DOCUMENT`. Keywords are extracted with `AI_COMPLETE` and mapped to process and people entities. |
| Agents | • `RETAIL_BON.PUBLIC.RETAIL_ANALYST_AGENT`: ontology search plus 8 semantic view tools, with a root-cause playbook<br>• `RETAIL_BON.PUBLIC.RETAIL_ANALYST_AGENT_NO_ONTOLOGY`: the 6 retail semantic views only, kept for comparison |
| Demo assets | `ontology_demo.html` (slide deck), `demo-guide.md`, `sample-questions.md` |

## 2. Prerequisites

**Account features**
- **Business Ontology (Private Preview).** It must be enabled on the account. Check with `SELECT SYSTEM$GET_ONTOLOGY_SUMMARY();`. If that errors, ask your Snowflake team to enable it first; scripts `03b`, `09` and `14` and the agent's ontology tool depend on it.
- **Cortex AI functions** `AI_PARSE_DOCUMENT` and `AI_COMPLETE`, with model `llama3.3-70b`, in your region. If the model isn't available, enable cross-region inference: `ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';` (needs ACCOUNTADMIN).
- **Cortex Agents and Cortex Analyst** (semantic views).
- **Anaconda packages** for Snowpark Python. Script 11 uses `reportlab` to generate the PDFs, so accept the Anaconda terms in Snowsight: **Admin » Billing & Terms**.

**Role.** The scripts were built as ACCOUNTADMIN. A custom role needs these privileges:
- `CREATE WAREHOUSE` and `CREATE DATABASE`;
- `CREATE AGENT` on the `PUBLIC` schema;
- usage on the `SNOWFLAKE.CORTEX_USER` database role;
- the Business Ontology privileges to create domains and approve terms.

**Warehouse.** Script 01 creates `RETAIL_BON_WH` (XSMALL, auto-suspend 60 s).

**Client.** Run the scripts in any client that runs multi-statement SQL, such as a Snowsight worksheet, SnowSQL or Cortex Code. Run each file top to bottom in one session; the ontology scripts approve nodes "created in this session".

## 3. Build order

Run the scripts in this exact order. They're all in the `scripts/` folder. Some numbers are out of sequence on purpose: the semantic views need the People and Process objects, and the agents need the semantic views.

| Step | Script | What it does | Notes |
|---|---|---|---|
| 1 | `01_setup.sql` | Warehouse, database, the 6 retail schemas | |
| 2 | `02_data_merchant_product.sql` | Merchants, storefronts, locations, org units, products, SKUs, brands, categories, attributes. Also `MERCHANT_ORG.EMPLOYEE_SRC` | |
| 3 | `02_data_offers_customer.sql` | Price lists, prices, promotions, inventory, customers, loyalty, sessions, recommendations | |
| 4 | `02_data_orders_finance.sql` | Orders, lines, shipments, returns, suppliers, POs, payments, refunds, invoices, chargebacks, payouts, GL | |
| 5 | `05_people_schema.sql` | `PEOPLE` schema and tables | Two scripts start with `05_`. This one goes first; `05_agent_no_ontology.sql` runs at step 16. |
| 6 | `06_people_data.sql` | Roles, skills, certifications and employees: corporate IDs come from `EMPLOYEE_SRC`, frontline IDs are 5001 and up. Also reviews and job descriptions. Replaces `MERCHANT_ORG.EMPLOYEE` with a view over `PEOPLE.EMPLOYEE` and drops `EMPLOYEE_SRC` | |
| 7 | `07_people_keywords.sql` | `AI_COMPLETE` extracts keywords from reviews and job descriptions and maps them to skills, certifications, responsibilities and behaviors | AI step, several minutes |
| 8 | `08_link_employees.sql` | Adds employee-ID columns to operational tables (picker, packer, inspector, buyer, receiver, approver, handler, owner, enterer) and creates the `EMPLOYEE_TASK_OUTCOME` view | Must run after the step 2–4 data scripts |
| 9 | `10_process_schema.sql` | `PROCESS` schema, `GOVERNANCE_DOCS` stage (SSE encryption, directory table) and process tables | |
| 10 | `11_process_docs.sql` | Seeds 20 governance documents, 8 processes, 32 activities, dependencies, preconditions, 12 controls and 10 failure modes. The `RENDER_GOVERNANCE_DOCS()` procedure writes 20 PDFs to the stage | Needs `reportlab`. SOP-FUL-001 v2.0 deliberately drops the "Verify Size and SKU" step |
| 11 | `12_process_extract.sql` | `AI_PARSE_DOCUMENT` (LAYOUT mode) on every PDF, then `AI_COMPLETE` keyword extraction and mapping to canonical entities. Creates `DOCUMENT_ENTITY_COVERAGE` | AI step, several minutes. The last query should show about 99% mapped |
| 12 | `13_process_execution.sql` | Seeds the four root-cause stories and creates `DOCUMENT_VERSION_WINDOW`, `ACTIVITY_EXECUTION`, `PROCESS_INCIDENT` and `ACTIVITY_LINEAGE`. Adds `REFUND.SECOND_APPROVER_EMPLOYEE_ID` | Uses temporary tables and session variables, so run it as one session |
| 13 | `03_semantic_views.sql` | All 8 semantic views | Needs `PEOPLE` and `PROCESS` objects, so it runs here and not at step 3 |
| 14 | `03b_ontology_base.sql` | 6 retail ontology domains, 50 nodes, 63 relationships, 59 semantic view links | Business Ontology |
| 15 | `04_agent.sql` | `RETAIL_ANALYST_AGENT` (ontology plus 8 tools) | |
| 16 | `05_agent_no_ontology.sql` | `RETAIL_ANALYST_AGENT_NO_ONTOLOGY` | |
| 17 | `09_people_ontology.sql` | `Retail BON - People` domain and links to Employee and retail nodes. Replaces the Employee definition | Business Ontology |
| 18 | `14_process_ontology.sql` | `Retail BON - Process` domain, 21 nodes, 60 relationships, 33 representations | Business Ontology |

## 4. The four seeded root-cause stories

`13_process_execution.sql` seeds three of the stories by changing labels or assignments only, so totals don't change. The fourth comes straight from the existing data. The original values are kept in `PROCESS.SEED_BACKUP_*`, and every run first restores them, so the script can be re-run safely.

| # | Story | What is seeded |
|---|---|---|
| 1 | SOP-FUL-001 v2.0 (2026-01-01) removed the size check, so wrong-size Apparel returns rise among uncertified pickers | 120 Apparel returns from 2026 shipments picked by pickers without the Apparel Sizing cert are relabelled `WRONG_SIZE`, along with their refunds |
| 2 | Manual product attributes cause not-as-described returns | 150 attribute rows are swapped between `MANUFACTURER_FEED` and `MANUAL_ENTRY`. Products with high not-as-described rates become manual, often entered by the merchandiser without the Product Data Steward cert |
| 3 | Late or short supplier POs lead to stockouts and then late shipments | Nothing. `ACTIVITY_LINEAGE` derives it from the existing data |
| 4 | Refunds over 150 skip the required second approval | `SECOND_APPROVER_EMPLOYEE_ID` is filled from CS Managers. About 11% are left empty, mostly where the first approver lacks Refund Authority L2 |

If you re-run any `02_*` or `08` script, drop the `PROCESS.SEED_BACKUP_*` tables before re-running 13. Otherwise the restore step writes stale values.

## 5. Verify the build

Run these checks after step 18.

```sql
-- Object counts
SELECT COUNT(*) FROM RETAIL_BON.INFORMATION_SCHEMA.SEMANTIC_VIEWS;   -- 8
SHOW AGENTS IN SCHEMA RETAIL_BON.PUBLIC;                               -- 2 agents
SELECT COUNT(*) FROM DIRECTORY(@RETAIL_BON.PROCESS.GOVERNANCE_DOCS);   -- 20 PDFs
SELECT ROUND(100*AVG(IFF(CANONICAL_ENTITY_ID IS NOT NULL,1,0)),1)
FROM RETAIL_BON.PROCESS.DOCUMENT_KEYWORD;                              -- about 99%

-- Story 1 signal: wrong-size incidents per 1,000 picks
SELECT GOVERNING_SOP_VERSION, PERFORMER_CERTIFIED, COUNT(*) PICKS,
       ROUND(1000*SUM(IFF(EXECUTION_ID IN (SELECT INCIDENT_ID FROM RETAIL_BON.PROCESS.PROCESS_INCIDENT WHERE FAILURE_MODE_ID = 1),1,0))/COUNT(*),1) PER_1K
FROM RETAIL_BON.PROCESS.ACTIVITY_EXECUTION WHERE TASK_TYPE = 'PICK' GROUP BY 1,2 ORDER BY 1,2;
-- expect v2.0 / uncertified (about 30) far above v2.0 / certified (about 2)

-- Root-cause mix
SELECT FAILURE_MODE_NAME, PRIMARY_ROOT_CAUSE, COUNT(*) FROM RETAIL_BON.PROCESS.PROCESS_INCIDENT GROUP BY 1,2 ORDER BY 1,3 DESC;

-- Ontology: expect 8 domains, about 92 nodes
SELECT d.value:name::STRING, d.value:termCount
FROM (SELECT PARSE_JSON(SYSTEM$GET_ONTOLOGY_SUMMARY()) J) s, LATERAL FLATTEN(input => s.J:domains) d
WHERE d.value:name::STRING LIKE 'Retail BON%';
```

Smoke-test the agent. It should call the `process` and `orders_supply_chain` tools and name SOP-FUL-001 v2.0 and the Apparel Sizing certification:

```sql
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN('RETAIL_BON.PUBLIC.RETAIL_ANALYST_AGENT',
 $${"messages":[{"role":"user","content":[{"type":"text","text":"Why did wrong-size Apparel returns go up in 2026? Give the root cause."}]}],"stream":false}$$);
```

The exact numbers vary a little between builds, because the employee assignments are hash-based and the AI extraction is not fully deterministic. The direction and size of every signal should match the table in `ontology_demo.html` (slide "Trace a problem through all three layers").

## 6. Run the demo

1. Open `ontology_demo.html` in a browser. Use the arrow keys or Space to move between slides and N to show speaker notes. The deck is self-contained, with no network calls.
2. Follow `demo-guide.md` for the 10-minute talk track.
3. Use `sample-questions.md` to compare the two agents in Snowflake Intelligence or with `DATA_AGENT_RUN`. Sections 6 and 7 cover People and Process root cause.

## 7. Known gotchas

**Ontology writes**
- **Index lag.** Newly approved ontology nodes can take a few minutes to appear in the agent's `business_ontology` search.
- **Re-running ontology scripts.** Nodes, relationships and links that already exist return "already exists" errors. In a multi-statement run the first error stops the script, so on a re-run delete the domains first (business-ontology skill or `SYSTEM$DELETE_*`), or run only the missing statements.
- **Labels.** Standard relationship types (`HAS_PART`, `MEASURES`, …) take `''` as the label. `NULL` fails.
- **No self-edges.** A node can't have a relationship to itself, so activity-to-activity dependencies live only in `PROCESS.ACTIVITY_DEPENDENCY`.
- **Employee edit card (09).** `09_people_ontology.sql` replaces the base Employee definition from `03b` through an edit card, then approves it. If you change the definition in `03b`, keep it different from the People version, or the edit card has nothing to change.

**SQL and semantic views**
- **Semantic view columns** in `SEMANTIC_VIEW(...)` results are named after the dimension or metric alias (for example `INCIDENT_SOP_VERSION`), not the base column.
- **Literal arguments.** `SYSTEM$` ontology functions need literal arguments, so you can't build them from a query result. You can batch them with `UNION ALL` of literal `SELECT`s.

**Clients**
- **Agent DDL delimiter.** In some clients, `CREATE AGENT … FROM SPECIFICATION` only accepts `$$` as the delimiter.
- **Snow CLI with browser SSO.** Connections that use `externalbrowser` or OAuth can't run unattended. Use a worksheet or a key-pair connection for scripted runs.

## 8. Teardown

```sql
DROP AGENT IF EXISTS RETAIL_BON.PUBLIC.RETAIL_ANALYST_AGENT;
DROP AGENT IF EXISTS RETAIL_BON.PUBLIC.RETAIL_ANALYST_AGENT_NO_ONTOLOGY;
DROP DATABASE IF EXISTS RETAIL_BON;
DROP WAREHOUSE IF EXISTS RETAIL_BON_WH;
```

The ontology domains live outside the database, so dropping `RETAIL_BON` doesn't remove them. Delete the 8 `Retail BON - …` domains separately with the business-ontology skill ("delete domain Retail BON - Process", and so on).

## 9. File reference

| File | Purpose |
|---|---|
| `scripts/01_setup.sql` … `scripts/14_process_ontology.sql`, `scripts/03b_ontology_base.sql` | Build scripts (order in §3) |
| `ontology_demo.html` | Slide deck, including the Process map and root-cause slides |
| `ontology_learnings.html` | Notes on lessons from building the ontology |
| `demo-guide.md` | Talk track |
| `sample-questions.md` | Questions to compare the two agents |
| `requirements.md` | Original requirements |
| `infographics/` | SVG and PNG diagrams (local only, not in the repository) |
| `merchant usecases/` | Background material (local only, not in the repository) |
