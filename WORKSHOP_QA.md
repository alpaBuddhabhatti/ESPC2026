# ESPC 2026 — Workshop questions and answers

Use these questions during or after the hands-on labs. Try answering each question before reading the explanation.

## 1. Fabric storage and architecture

### Q1. What does a Lakehouse Delta table look like physically?
Open the Bronze campaigns table after Lab 2 and select File preview. You will see Parquet files and a _delta_log directory. Parquet stores columnar data; the Delta transaction log records changes and identifies the active files. Together they support transactional consistency and version history, subject to retention.

### Q2. Why are there several Parquet files for a small table?
Writes, appends and overwrites can create multiple files. Older files may remain for retention and time travel. The Delta log determines which files belong to the current snapshot. Never count rows by reading every physical file indiscriminately or delete files manually.

### Q3. What is stored behind a Fabric Warehouse table?
Warehouse data is stored in Delta Parquet format in OneLake. The Warehouse engine manages storage, transactions and SQL operations. Unlike a Lakehouse table managed through Spark, Warehouse tables are managed through supported T-SQL operations. Do not manipulate their physical files.

### Q4. What is the Lakehouse SQL analytics endpoint?
It is an automatically provisioned SQL interface for querying Lakehouse Delta tables using T-SQL. It supports reporting, SQL views, cross-database queries and supported SQL security. It is read-only for Lakehouse table data; Spark or supported ingestion tools perform data writes. SQL metadata objects such as views can be created.

### Q5. Why use a Warehouse if the Lakehouse already has a SQL endpoint?
Choose Warehouse for SQL-based transformations, writable SQL tables, dimensional modelling and SQL-centric teams. Choose the Lakehouse for Spark, files and flexible engineering. A separate Warehouse is not mandatory for reporting.

### Q6. Do we need Gold in both?
No. One authoritative Gold layer is sufficient unless a justified serving or isolation requirement exists. Our revised target is Lakehouse Bronze/Silver and Warehouse Gold. The migration of legacy incremental and feedback paths is not yet complete.

## 2. Data engineering

### Q7. Why use metadata-driven pipelines?
A reusable pipeline reads configuration to decide which sources to ingest, where to write and how to process them. Adding a source can require configuration rather than a new pipeline, provided the source fits the supported pattern.

### Q8. What is the difference between full and incremental load?
Full load replaces or reloads a complete dataset. Incremental load processes new or changed records/files. Incremental processing needs reliable keys, version or watermark rules, replay handling and audit checks.

### Q9. Why do we need Bronze and Silver?
Bronze retains source-level data and lineage; Silver standardises, validates and deduplicates it. Gold applies business definitions and dimensional modelling.

### Q10. How do we avoid duplicate records?
Use file-level audit checks and business-key deduplication or MERGE with version rules. File-level tracking alone does not guarantee exactly-once processing.

### Q11. Why use a notebook rather than a pipeline?
Pipelines orchestrate and move data; notebooks implement flexible transformations using Spark. SQL is often preferable for straightforward relational transformations in a Warehouse.

### Q12. What happens when a pipeline fails?
Inspect the failed activity, error and audit records. Correct the cause and replay only the appropriate scope. Do not blindly rerun a full load after incremental processing.

## 3. Fabric Data Agent and Microsoft Foundry

### Q13. Can one Foundry solution use multiple Fabric Data Agents?
Yes, a solution can integrate multiple published Fabric Data Agents, for example Sales, Inventory and Finance. Depending on the supported Foundry agent configuration and tool limits, expose them as separate tools or use an orchestrator with specialist agents. Verify the available connection and authentication options in your project.

### Q14. How does Foundry decide which Data Agent to call?
The orchestrating model can select tools using their names, descriptions, instructions and the user's question. Selection is probabilistic. For stricter control, implement explicit routing in application code or a supported workflow, and validate the chosen tool and permissions.

| User question | Suggested routing |
|---|---|
| Why did Electronics revenue decline? | Sales agent; Inventory agent if stock evidence is needed |
| Which products are below reorder point? | Inventory agent |
| What is the value of completed refunds? | Finance or refunds agent, according to ownership |
| Is the sales decline related to stock shortages? | Sales and Inventory agents; compare evidence without claiming causation |

### Q15. What if multiple agents can answer the same question?
Define clear domain ownership and tool descriptions. Use a preferred authoritative source for overlapping metrics, request clarification for ambiguous questions, and reconcile conflicting results instead of silently choosing one.

### Q16. How do we make a Data Agent accurate?
Select only relevant tables, define business terminology and relationships, provide example questions and queries, and compare responses with trusted SQL benchmarks. Test ambiguous, unsupported and out-of-scope questions.

### Q17. Why use Foundry if Fabric already has a Data Agent?
A Data Agent provides natural-language access to enterprise data. Foundry can orchestrate tools, combine evidence across systems, evaluate and trace responses, and support application integration. It is not necessary for every simple data question.

### Q18. Can AI prove why sales declined?
Not from correlation alone. It can identify contributing changes and suggest hypotheses. Additional evidence and human review are required for causal conclusions.

### Q19. How do we secure multiple agents?
Use supported identities, least-privilege permissions and source-level security. Verify the effective identity and access for every tool. Routing instructions are not a security boundary.

### Q20. How do we troubleshoot an incorrect answer?
Check the chosen agent, generated query, data freshness, metric definitions, permissions and orchestration trace. Compare with SQL and evaluate the response against known results.

## 4. Deployment and cost

### Q21. Why create DEV, TST and PRD workspaces?
Separate development, testing and production responsibilities. The workshop builds in DEV, uses TST for deployment practice and reserves PRD.

### Q22. Does deployment copy the data?
Do not assume it does. Git integration and deployment pipelines primarily manage supported item definitions; target connections, permissions and data loading must be validated separately.

### Q23. How can we reduce Fabric cost?
Avoid unnecessary copies, repeated full loads and excessive small files; select suitable compute and capacity, and monitor consumption with capacity metrics.

## Further reading
- [Lakehouse SQL analytics endpoint](https://learn.microsoft.com/en-us/fabric/data-engineering/lakehouse-sql-analytics-endpoint)
- [Fabric Warehouse](https://learn.microsoft.com/en-us/fabric/data-warehouse/data-warehousing)
- [Fabric Data Agent](https://learn.microsoft.com/en-us/fabric/data-science/concept-data-agent)

These are conceptual answers and design examples, not evidence that every optional integration has been executed in the workshop environment.

## 5. Fabric access and account restrictions

### Q24. How can I access Microsoft Fabric if I do not have a work or school account, or my organisation restricts Fabric trial access?

Microsoft provides a personal-email route for independent learning. If eligible, register for an Azure free account using your personal email, create an organisational user in Microsoft Entra ID, sign in to Fabric with that user and activate the Fabric trial. Phone and payment-card verification may be required. Trial availability and eligibility apply. Do not use a personal tenant to bypass organisational security policies or process restricted company data.

**References:** [Microsoft Learn — Start a Fabric trial with a personal email](https://learn.microsoft.com/en-us/fabric/fundamentals/free-trial-account-personal-email) · [Azure free account](https://azure.microsoft.com/free/).

### Q25. Do Fabric AI Functions incur separate GPT model charges in addition to Fabric capacity?

Built-in model calls consume Fabric capacity under the Copilot and AI meter (AI Functions operation), separately from Spark or other execution compute. No separate Azure OpenAI subscription is required for the built-in endpoint. With a custom model endpoint in pandas or PySpark, the external provider bills model usage and Fabric compute charges still apply. Model token rates vary; monitor AI Functions and Spark separately in Capacity Metrics. Built-in AI Functions require eligible paid capacity and tenant settings.

**Reference:** [Billing for AI Functions](https://learn.microsoft.com/en-us/fabric/data-science/ai-functions/billing) · [AI Functions overview](https://learn.microsoft.com/en-us/fabric/data-science/ai-functions/overview) · [Customize AI Functions with PySpark](https://learn.microsoft.com/en-us/fabric/data-science/ai-functions/pyspark/configuration).
