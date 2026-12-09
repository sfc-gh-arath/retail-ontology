# Retail Ontology on Snowflake (Retail BON)

> **Note:** Business Ontology in Snowflake Horizon Catalog is a preview feature and is rolling out in phases. Check that it is available in your account before you start.
>
> **Note:** Based on the latest recommendations in the Snowflake documentation, we will soon update this codebase to use Cortex Sense instead of Business Ontology search.


https://github.com/user-attachments/assets/703ab135-ad6f-4664-a1a6-807635e25463



The above video provides a 2.5-minute walkthrough: architecture, governance documents, the ontology graph, and the agent tracing a root cause in Snowflake CoWork. 

An end-to-end example of a **business ontology for a direct-to-consumer retailer**, built entirely on Snowflake. It connects three layers of the business:

- **People:** who does the work (roles, skills, certifications, reviews, tasks).
- **Process:** how the work is governed (SOPs, policies, controls, failure modes).
- **Data:** what happened (orders, shipments, returns, payments, inventory, customers).

A Cortex Agent uses all three layers to answer *"what"*, *"how much"* and *"why"* questions. For example, *"Why did wrong-size returns rise?"* is traced from the metric, to a change in an SOP, to uncertified pickers.




## What's inside

| Layer | Snowflake features |
|---|---|
| Source | Synthetic retail, workforce and governance data. Governance documents are PDFs on an internal stage. |
| Transformation | SQL, a Snowpark Python procedure (generates the PDFs), `AI_PARSE_DOCUMENT` and `AI_COMPLETE` (extract and map keywords from reviews, job descriptions and SOPs) |
| Semantic | One semantic view per domain: product, offers and inventory, merchant and organization, customer, orders and supply chain, finance, people, process |
| Ontology | Business Ontology domains named `Retail BON - …`, with entities, metrics, definitions, synonyms and relationships across domains, each linked to its semantic view entity or metric |
| Agent | `RETAIL_ANALYST_AGENT` (ontology search plus Cortex Analyst tools, with a root-cause playbook) and `RETAIL_ANALYST_AGENT_NO_ONTOLOGY` for comparison |

The data includes four root-cause stories you can demo:
1. A fulfillment SOP revision removed the size check, and wrong-size returns rose among uncertified pickers.
2. Manually entered product attributes drive "not as described" returns.
3. Late or short supplier deliveries cause stockouts, then late customer shipments.
4. Large refunds skip the required second approval, mostly when the first approver isn't certified.

## Repository layout

| File | Purpose |
|---|---|
| `scripts/01_setup.sql` | Warehouse, database and retail schemas |
| `scripts/02_data_*.sql` | Synthetic retail data (merchant/product, offers/customer, orders/finance) |
| `scripts/05_people_schema.sql` … `scripts/08_link_employees.sql` | People layer: schema, data, AI keyword extraction, employee links into operational tables |
| `scripts/10_process_schema.sql` … `scripts/13_process_execution.sql` | Process layer: schema and stage, governance documents and PDFs, document parsing and extraction, executions, incidents and root-cause stories |
| `scripts/03_semantic_views.sql` | All semantic views |
| `scripts/03b_ontology_base.sql`, `scripts/09_people_ontology.sql`, `scripts/14_process_ontology.sql` | Business Ontology domains, nodes, relationships and representations |
| `scripts/04_agent.sql`, `scripts/05_agent_no_ontology.sql` | Cortex Agents |
| `SETUP_GUIDE.md` | **Start here.** Prerequisites, the exact build order, verification queries, gotchas and teardown |
| `sample-questions.md` | Questions that show the difference between the agent with the ontology and the one without |

## How to use it

1. **Check the prerequisites** in `SETUP_GUIDE.md` §2:
   - Business Ontology enabled on the account (Private Preview);
   - Cortex AI functions;
   - Cortex Agents;
   - Anaconda packages, for `reportlab`;
   - a role that can create databases, warehouses and agents.
2. **Run the scripts in `scripts/`, in the order in `SETUP_GUIDE.md` §3.** The order isn't strictly numeric: the semantic views and ontology run after the People and Process scripts. Run each file top to bottom in one session, in a Snowsight worksheet or any multi-statement SQL client.
3. **Verify the build** with the queries in `SETUP_GUIDE.md` §5, and smoke-test the agent.
4. **Run the demo.** Ask the questions in `sample-questions.md` to both agents in Snowflake Intelligence.
5. **Tear down** with `SETUP_GUIDE.md` §8. The ontology domains have to be deleted separately from the database.

## Notes

- All data is synthetic. Employees are identified only by ID, with no names or PII.
- Counts and rates vary a little between builds, because the AI extraction isn't fully deterministic and the employee assignments are hash-based. The direction of every story stays the same.
- Business Ontology is a Private Preview feature, and its `SYSTEM$` functions may change.
