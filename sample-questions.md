Here are questions grouped by what the ontology adds. With the ontology, `RETAIL_ANALYST_AGENT` should answer from governed definitions. `RETAIL_ANALYST_AGENT_NO_ONTOLOGY` has to rely on its tool descriptions and its own judgment.


### 1. Definitions and formulas
Only the ontology agent can quote a governed definition, formula and exclusions.
- "How is Net Sales defined? Does it include shipping and tax?"
- "What's the formula for Refund Rate, and how is it different from Return Rate?"
- "What does Available Units mean, and why can't I sum it across months?"
- "Define Gross Margin %."

**Expect:** the ontology agent cites names like `Retail BON - Orders & Supply Chain.Net Sales` and its exclusions, such as leaving out cancelled orders. The other agent infers definitions from tool descriptions or its own knowledge.

### 2. Synonyms and business jargon
These words appear only as ontology synonyms, not in the semantic views.
- "What's our ATS for Outdoor at the Reno DC?" (ATS = Available Units)
- "Show OOS rate by fulfillment location." (OOS = Stockout Rate)
- "What's the decline rate by tender type?" (Payment Failure Rate)
- "How many FTEs does each brand house have?" (Headcount; brand house = Merchant)
- "What's our dispute rate?" (Chargeback Rate)
- "Basket size by channel last quarter." (Average Order Value)

**Expect:** the ontology agent maps each term. The other agent may guess, ask you to clarify, or pick the wrong metric.

### 3. How the domains connect
The ontology stores relationships between concepts, and each definition names the concepts it connects to.
- "How does a Refund relate to a Payment and an Order Return?"
- "Walk me from a Customer to the money the Merchant finally receives."
- "Which concepts link inventory to sales?"

**Expect:** the ontology agent describes the chain from governed definitions: Customer places Sales Order → Payment settles it → Captured Payments feed Merchant Payout. The other agent relies on the few links I wrote into its instructions.

### 4. Why, and what drives what
The ontology says Return Rate drives Refund Rate, and Net Sales derives AOV.
- "Why did refund rate go up for Northwind Apparel in 2026?"
- "What drives our refund rate, and is it explained by returns?"
- "If return rate drops by 1 point, what other metrics should move?"

**Expect:** the ontology agent follows the chain from Refund Rate to Return Rate to Order Return reasons and measures each step. The other agent is more likely to just break the number down by dimension.

### 5. Ambiguous terms
- "What's our revenue?" (Net Sales, Captured Payments and GL revenue recognized are different numbers.)
- "What's the margin on Electronics?" (Product initial margin vs order Gross Margin %)
- "How much inventory do we have?" (On-hand vs available, latest snapshot)
- "How many customers do we have?" (All vs active vs buyers)

**Expect:** the ontology agent names the governed concept or asks which one you mean. The other agent picks one, and it may differ from run to run.

### 6. People: skills, certifications and who did the work
The People layer links each employee (by EMPLOYEE_ID only, no names) to roles, skills, certifications, reviews and the tasks they performed.
- "Do uncertified pickers cause more wrong-size returns?"
- "Which roles have the lowest certification coverage?"
- "What skill gaps show up most in performance reviews?"
- "Is the dispute loss rate linked to the Chargeback Dispute Specialist certification?"

**Expect:** the ontology agent uses the `people` tool and the Employee relationships (picks, packs, inspects, approves). `RETAIL_ANALYST_AGENT_NO_ONTOLOGY` has no People or Process tool, so it can only use the employee IDs and certification flags in the orders and finance views, if it finds them.

### 7. Process and root cause
The Process layer comes from 20 governance PDFs (SOPs, policies, standards). It links each activity and control to the people who perform it and the data it touches, and traces each incident to a root cause.
- "Why did wrong-size Apparel returns go up in 2026? Give the root cause." (SOP-FUL-001 v2.0 removed the size check; uncertified pickers)
- "What is the root cause of not-as-described returns? Compare manual and feed attributes." (manual entry; merchandisers without the steward certification)
- "Which suppliers' late or short deliveries cause the most stockouts and late customer shipments?" (PO → stockout → late shipment lineage)
- "How often are large refunds issued without the required second approval, and why?" (POL-REF-001 dual approval; approvers without Refund Authority L2)
- "Which controls were retired, and when?" · "Which SOP version was in force for shipments in March 2026?"
- "What does SOP-FUL-001 say about verifying size, and what changed in v2.0?"

**Expect:** the ontology agent follows its root-cause playbook: the metric over time (data), then the SOP version and retired or skipped control (process), then performer certification (people), and answers with a causal chain and numbers. The other agent can see the symptom but not the document, control or certification behind it.

### 8. Control questions (both should match)
These are plain metric questions that need no ontology, so a big gap points to agent variance rather than the ontology.
- "Net sales by department last quarter, by currency."
- "Top 5 brands by units sold in 2026."
- "On-time delivery rate by carrier."

### How to compare
Run each question on both agents and note:
1. Did it cite a governed concept (domain.node)?
2. Did it pick the right metric?
3. Did it apply exclusions such as leaving out cancelled orders?
4. Did it flag ambiguity?
5. Which tools did it call?
6. For root-cause questions: did it name the process cause (SOP version, control) and the people cause (certification), with numbers for each link?

I can run this set against both agents and put the results in a comparison table if that's useful.