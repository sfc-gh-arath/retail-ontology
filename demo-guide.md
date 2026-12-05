# 10-Minute Demo: Business Ontology on Snowflake (Retail BON)

**Objects used:** the `RETAIL_BON` database, its 6 semantic views, the `Retail BON - …` ontology domains, and the agents `RETAIL_ANALYST_AGENT` (with the ontology) and `RETAIL_ANALYST_AGENT_NO_ONTOLOGY` (without it).

---

## 0:00–2:30 — The problem: data is governed, meaning isn't

**Talk track:**
> "Most companies have governed tables and even semantic views. But ask three teams what 'revenue' is and you get three answers. AI agents make this worse: they answer confidently with whichever number they find first."

**Problems an ontology solves:**
| Problem | Retail BON example |
|---|---|
| **Same word, different numbers** | "Revenue" could be Net Sales from orders, Captured Payments from finance, or GL revenue recognized. |
| **Jargon the data doesn't contain** | Business users say "ATS", "OOS", "basket size" or "brand house". No column has those names. |
| **Domains are separate** | Orders and Finance are different semantic views. Nothing says a Refund reimburses an Order Return. |
| **"Why" questions need a causal chain** | Refund Rate rises *because* Return Rate rises. That knowledge lives in people's heads. |
| **Definitions drift** | The semantic view metric changes and the documented definition doesn't, or the other way round. |

**Show (30 sec):** ask the **no-ontology agent** "What's our OOS rate by warehouse?" or "What's our revenue?" Point out that it guesses, asks, or picks one interpretation without saying why.

---

## 2:30–7:00 — How the Snowflake ontology layer addresses it

Walk through the features in this order, showing each one on Retail BON.

**1. Domains and nodes (governed vocabulary)** — 1 min
- There are 6 domains that mirror the business: Product, Offers, Merchant, Customer, Orders, Finance.
- Each node is an **Entity** (Customer, Sales Order, SKU) or a **Metric** (Net Sales, Refund Rate).
- Each node carries a definition, synonyms, a formula and exclusions for metrics, and a steward.
- **Show:** the *Net Sales* node, with its formula `SUM(NET_AMOUNT)`, the exclusion "cancelled orders", and the synonyms "revenue" and "net revenue".

**2. Typed relationships (the knowledge graph)** — 1 min
- There are 63 edges, 22 of them across domains.
- Types include HAS_PART, HAS_VARIANT, CLASSIFIES, MEASURES, DERIVES and custom labels such as *places*, *settles*, *reimburses* and *drives*.
- **Show:** the graph path Customer → *places* → Sales Order ← *settles* ← Payment ← *reverses* ← Refund → *reimburses* → Order Return.

**3. Representations (meaning linked to data)** — 45 sec
- Each node links to where it lives in Snowflake. Here that's 59 links to semantic view entities and metrics.
- A node can also link to tables, columns, dashboards, or external BI objects through Horizon.
- **Show:** *Refund Rate* → `FINANCE_PAYMENTS_SV.REFUND_RATE`. The definition and the computation are tied together.

**4. Governance workflow** — 45 sec
- Nodes go from **draft to approved**.
- Changes to live nodes go through **edit cards** that a steward reviews.
- Each node records its provenance (manual, imported from a semantic view, or AI-suggested) and keeps a change history.
- Domain-level access is checked at query time, so users see only the domains they're allowed to read.

**5. Building it quickly** — 30 sec
- You can bootstrap the ontology from existing semantic views, dbt manifests, table comments or documents, with AI extracting candidate nodes for you.
- It can also detect drift between the ontology and the semantic views.
- I built this demo with Cortex Code and the business-ontology skill.

**6. Agents use it** — 1 min
- The agent has a `business_ontology` search tool for meaning, and semantic views for numbers.
- **Show it live (side by side):** ask both agents "How is Refund Rate defined and what drives it?"
  - **With the ontology:** it cites `Retail BON - Finance & Payments.Refund Rate`, its formula, and the "Rises when Return Rate rises" link. Then it measures both rates.
  - **Without the ontology:** it infers a definition from the tool descriptions and slices by dimension.

---

## 7:00–9:30 — What makes Snowflake's approach different

| Differentiator | Why it matters |
|---|---|
| **Native, inside the data platform** | There's no separate graph database, glossary tool or sync pipeline. Meaning lives next to the data it describes. |
| **Linked to executable semantics** | Nodes point to semantic view metrics. The *definition* is governed and the *number* is computed by a governed metric, not by an LLM. |
| **One security model** | Snowflake access control covers the ontology, the semantic views and the tables. Agents respect the caller's privileges. |
| **Built for AI agents** | Cortex Agents search the ontology to resolve terms, settle ambiguity and follow relationships for "why" questions. |
| **Part of the Horizon catalog** | The ontology sits in the same catalog as lineage, data quality, tags and external BI metadata, so meaning can connect to Tableau or Power BI objects. |
| **Stewardship and provenance** | Draft, approve and edit-card review, a full history, and a record of where each node came from. You can see whether a definition is human-approved or AI-proposed. |

**Talk track:**
> "Other tools give you a glossary *about* your data. Snowflake puts the business meaning *in* the platform, linked to governed metrics, secured the same way, and used directly by agents."

---

## 9:30–10:00 — Close
- **Recap:** semantic views give consistent *numbers*, and the ontology gives consistent *meaning and connections*. Together they let agents answer "what", "how much" and "why".
- **Call to action:** start by bootstrapping from the semantic views you already have, have stewards approve the key metrics, then add ontology search to your agents.

---

### Before you present
- **Rehearse the ontology search first.** In my earlier tests, the agent's ontology search wasn't yet returning the Retail BON nodes. Ask `RETAIL_ANALYST_AGENT` "What is a Storefront in the business ontology?" and make sure it cites `Retail BON - …`. If it doesn't, show the graph in the Snowsight Business Ontology UI instead of the live agent comparison.
- **Check product status before you state it.** I haven't confirmed whether Business Ontology is in preview or generally available, or which features are in which state (import extraction, drift detection, external BI links, agent search). Confirm with current docs or the product team before presenting any of it as available.
- **Have backup questions ready:** "What's our ATS for Outdoor?", "What's our dispute rate?", and "Why did Northwind's refund rate rise?"