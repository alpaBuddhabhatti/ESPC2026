---
title: Production Notes, Tips, and Permissions
description: Load patterns beyond the workshop, other source types, tips for each lab, optimization points, and the permissions needed for Fabric, Data Agent, Fabric IQ, and Foundry
author: Alpa Buddhabhatti
ms.date: 2026-11-29
ms.topic: reference
keywords:
  - Microsoft Fabric
  - incremental load
  - change data capture
  - SharePoint
  - Dynamics 365
  - on-premises data gateway
  - Fabric Data Agent
  - Fabric IQ
  - Microsoft Foundry
  - permissions
estimated_reading_time: 15
---

## What the labs build and what they leave out

The labs load CSV files that are already in the Lakehouse. A production platform usually reads from databases, SaaS applications, and on-premises systems, and it has to cope with updates and deletes. Use these notes to plan those extensions and to check access before you repeat the labs in your own tenant. You do not need anything here to complete the labs.

| Topic             | In the labs                                          | Not in the labs                                      |
|-------------------|------------------------------------------------------|------------------------------------------------------|
| Load type         | Full load in Lab 2, append of new files in Lab 2.1   | Watermark loads from a database, change data capture |
| Updates           | Silver keeps the latest version of each business key | Upsert at ingestion time                             |
| Deletes           | Not handled; a missing record does not mean a delete | Hard-delete and soft-delete handling                 |
| Sources           | CSV files in Lakehouse Files                         | Databases, SharePoint, Dynamics 365, REST APIs       |
| Stored procedures | None                                                 | Procedure calls from a pipeline                      |
| Deployment        | Manual promotion in the portal                       | Automated release                                    |

Fabric features change often. Several items below are in preview, so check the linked Microsoft pages before you rely on them.

## Load patterns

### Full load

Each run replaces the target table. Lab 2 works this way: every active configuration row uses `full`, and the Copy activity overwrites the Bronze table and its schema.

* Good for small tables and reference data
* Simple to rerun, because the result does not depend on earlier runs
* Expensive for large tables, and it hides what changed between runs

### Incremental file load

Lab 2.1 adds new files without replacing Bronze. The pipeline appends each configured file once, and the audit tables record which file names have already succeeded.

* The pipeline does not discover new file names. You add the exact name to the configuration.
* A file name that already succeeded is skipped, even when its content has changed.
* Replaying an append can duplicate rows, so check the audit tables before a retry.
* Silver then keeps one current row for each business key, using `_source_version` to decide which version wins.

### Delta load with a watermark

A delta load reads only the rows that changed since the last successful run. The name refers to changed rows; it has nothing to do with the Delta table format. The source needs a column that always moves forward when a row changes, such as a modified timestamp or a `ROWVERSION`.

1. Read the last successful watermark for the table from a control table.
2. Capture the new upper bound before you extract, for example the current maximum of the column.
3. Extract the rows between the two values.
4. Land and validate the rows.
5. Save the new upper bound as the watermark only after validation succeeds.

```sql
SELECT *
FROM dbo.Orders
WHERE ModifiedAt > @LastWatermark
  AND ModifiedAt <= @NewWatermark;
```

A failed run leaves the old watermark in place, so the next run reads the same window again. Use a second column as a tie-breaker when many rows can share one watermark value.

Copy job in Fabric Data Factory handles this for you. It keeps the state of the last successful run, supports `ROWVERSION`, datetime, date, and integer watermark columns, and resumes from the last successful run after a failure.

### Updates with upsert or merge

An update needs a stable key so that the changed row replaces the old one. You have three places to do it:

* Copy activity with a Lakehouse table destination: choose **Upsert** as the table action and select the key columns
* Copy job: choose **Merge** as the update method
* Notebook: use a `MERGE` statement, which is how the Lab 3 notebook publishes Silver

The following statement shows the pattern. It is an illustration, not the code in the lab notebook.

```sql
MERGE INTO silver.refunds AS target
USING staged_refunds AS source
  ON target.refund_id = source.refund_id
WHEN MATCHED AND source._source_version > target._source_version
  THEN UPDATE SET *
WHEN NOT MATCHED
  THEN INSERT *;
```

The version check stops an older record that arrives late from replacing a newer one. Lab 2.1 tests this case with refund `2`.

### Deletes

A watermark never sees a deleted row, because the row is no longer there to read. Choose one of these approaches for each source:

| Approach            | How it works                                                            | Use it when                                       |
|---------------------|-------------------------------------------------------------------------|---------------------------------------------------|
| Change data capture | The source records inserts, updates, and deletes; the load applies them | The source supports it and you need exact deletes |
| Soft-delete flag    | The source marks a row as deleted and updates its modified time         | The application already keeps deleted rows        |
| Key comparison      | Compare the full list of source keys with the target on a schedule      | No other signal exists and the table is not huge  |
| Mirroring           | Fabric keeps a replica in step with the source, including deletes       | The source is a supported database                |

Decide what a delete means in Silver and Gold as well. A closed or flagged row is often safer than removing history that a report already used.

### Change data capture and history

Copy job can read change data capture from a source that has it enabled. It then replicates inserts, updates, and deletes.

* The Merge method keeps only the current state of each row. A deleted source row is removed from the target.
* The SCD Type 2 method keeps history. A changed row closes the old version and adds a new one, and a deleted row is closed and not removed. Copy job adds `Valid_From`, `Valid_To`, and `Is_Current` columns.

Use watermark-based copy when the source has no change data capture and you only need inserts and updates.

### Stored procedures

The Stored procedure activity runs a procedure from a pipeline. It supports Fabric Warehouse, Fabric SQL database, Azure SQL Database, Azure SQL Managed Instance, Azure Synapse Analytics, SQL Server, and Amazon RDS for SQL Server.

* Refresh the Warehouse copies of Gold after the notebooks finish
* Update a watermark control table after a validated load
* Run a merge in a Warehouse after staging data

The SQL analytics endpoint of a Lakehouse cannot write to Lakehouse tables. Change Lakehouse tables with a notebook, and run the notebook from the pipeline with a Notebook activity. For a short SQL statement that is not a procedure, use the Script activity.

### Choosing a tool

| Option    | Copies data | Best for                                                            |
|-----------|-------------|---------------------------------------------------------------------|
| Shortcut  | No          | Data that can stay where it is, such as files in SharePoint or ADLS |
| Mirroring | Yes         | A managed, near real-time replica of a supported database           |
| Copy job  | Yes         | Full, incremental, or change data capture loads without a pipeline  |
| Pipeline  | Yes         | Orchestration, control tables, and custom logging, as in Lab 2      |
| Notebook  | Yes         | APIs or logic that need custom code                                 |

## Other source types

The labs use one source type. The following notes show where to start for the others. Each source keeps its own rules for changes: a checkpoint or delta token tells you where to resume, but it is not a record version you can sort on.

### On-premises databases

1. Install the on-premises data gateway on a machine inside the network that can reach the database. Fabric pipelines need gateway version 3000.214.2 or later.
2. Allow outbound connections from the gateway to `*.frontend.clouddatahub.net`. The gateway does not need inbound ports.
3. In Fabric, open **Settings** > **Manage connections and gateways**, create a connection, choose **On-premises**, and select the gateway.
4. Use that connection in a Copy activity, Copy job, or Dataflow Gen2.

Gateway permissions are managed separately from workspace roles, so a workspace Contributor still needs access to the gateway connection. For a source inside an Azure virtual network, use a virtual network data gateway. SQL Server can also be mirrored into OneLake; check the supported versions first.

### SharePoint

* For files in a document library or OneDrive, create a OneLake shortcut from the Lakehouse. The files stay in SharePoint and appear under **Files**. The connection can sign in with an organizational account, a workspace identity, or a service principal, and that identity needs at least read access to the site.
* For lists, use the SharePoint Online List connector as a source in a Copy activity, Copy job, or Dataflow Gen2. Copy job supports full load only for lists.
* For changes in a list, filter on the `Modified` column with a query in a pipeline and upsert by the item ID.
* A deleted list item disappears from the list, so use a key comparison to find deletes.
* Mirroring for SharePoint lists is in preview.

### Dynamics 365 and Dataverse

Use **Link to Microsoft Fabric** in Power Apps. Dataverse creates shortcuts in OneLake, a Lakehouse, and a SQL analytics endpoint, and it keeps them up to date as data changes. You do not build a pipeline. The link covers Dynamics 365 apps, including finance and operations apps.

* Tables need the **Track changes** property.
* The linked copy uses Dataverse storage, so check the storage cost.
* A Dataverse environment currently links to one Fabric workspace.
* When you need a copy that you control, use the Dataverse connector in a pipeline or Copy job.

### Other SaaS applications and REST APIs

* Use the built-in connector when one exists, for example Salesforce.
* Otherwise call the REST API from a Copy activity or a notebook, and handle authentication, paging, and throttling.
* Land the raw response in Bronze first, then shape it in Silver.
* Keep secrets in a managed connection or a supported secret store, never in the configuration table.

## Tips for each lab

### Lab 0 and Lab 1

* Choose a short unique suffix and use it in every name.
* Keep **Lakehouse schemas** selected when you create `lh_espc26_retail`. The labs write to the `bronze`, `silver`, and `quarantine` schemas; Gold is in the Warehouse.
* Upload 12 CSV files to `Files/source/retail`: the eleven operational files and `ingestion_config.csv`. Do not upload `manifest.json`, and keep `customer_feedback.csv` for Lab 3B.
* Refresh the explorer before you upload a file a second time.

### Lab 2 and Lab 2.1

* Run the setup notebook once. It creates the configuration and audit tables that the pipeline reads.
* Rebind every activity to your own Lakehouse connection before the first run. The template still carries the original workspace references.
* Check that every active row uses `full` before the first run.
* Run one pipeline at a time and follow progress on the **Output** tab.
* Put change files under `Files/BO1`, never in the Lab 2 source folder.
* After Lab 2.1, do not rerun the Lab 2 full load. It would overwrite Bronze.

### Lab 3

* Set `lh_espc26_retail` as the default Lakehouse first. The message `No default context found` means it is not attached.
* Publish Silver only when the quality gates pass.
* Publishing eleven tables is not one transaction. Investigate a partial failure before you rerun.
* Quarantine tables hold original records, so restrict access to them.

### Lab 3B

* AI Functions need a paid capacity, F2 or higher or any P edition, and the tenant setting for Copilot and Azure OpenAI features.
* Every call uses capacity. Test on a sample before you enrich a large table.
* The generated fields are marked `pending`. Treat them as candidates until someone reviews them.

### Lab 4

* Wait until the Gold tables appear in the SQL analytics endpoint before you run the Warehouse script.
* [warehouse_materialise.sql](sql/warehouse_materialise.sql) is for the first run. It creates copies and does not refresh them.
* `net_revenue` is sales after discount and before refunds. Do not subtract refunds twice.
* Save the benchmark result: £981,000 for September 2025 and £585,000 for September 2026.

### Lab 5

* Select only the tables that the questions need, and leave `customer_feedback` out.
* Put metric definitions, periods, and join keys in the agent instructions, and add example questions.
* Test in draft, then publish. Only a published agent appears in the OneLake catalog.
* In Foundry, remove the web search tool so that figures can only come from Fabric.
* Compare every figure with the Warehouse SQL result, and check the trace to confirm that the Fabric IQ tool was called.

### Lab 6

* Connecting Git needs the workspace Admin role. A commit does not deploy anything.
* Deployment copies item definitions, not Lakehouse data.
* Check every pipeline activity for DEV references after each deployment, including activities inside loops. See the [deployment guide](CICD-Fabric-Portal-Steps.md).

## Improvements and optimization

* Replace the file ledger with Copy job or a watermark table for database sources.
* Add delete handling and a late-arrival test for each source.
* Turn the Warehouse refresh into a stored procedure and call it from the pipeline after Gold succeeds.
* Move workspace and Lakehouse IDs into a variable library so that deployed pipelines do not carry DEV values.
* Run table maintenance (`OPTIMIZE` and `VACUUM`) on tables that receive many small appends.
* Check whether V-Order is on for Spark writes in your workspace. It speeds up reads at some cost to writes; the Copy activity applies it by default.
* Partition only large tables, and only on columns that queries filter by.
* Pre-aggregate common questions in Gold so that the Data Agent runs simple queries.
* Add alerts for failed pipeline runs, and review usage in the Fabric Capacity Metrics app before you resize capacity.

## Things to keep in mind

* A green pipeline run shows that the activities finished. It does not show that the data is correct, so reconcile counts and totals.
* An append that is replayed can duplicate rows. Inspect the audit tables before a retry.
* The SQL analytics endpoint can lag behind the Lakehouse. Allow for the delay before you decide that data is missing.
* Warehouse tables in this workshop are copies. They are stale until you refresh them.
* AI-generated text is a candidate until a person reviews it, and an agent's explanation is a hypothesis unless the data supports it.
* Fabric IQ is in preview. Answers that leave Fabric are processed under the Foundry terms, so check your data boundary rules.
* Agent calls, AI Functions, Spark sessions, and model deployments all consume capacity or incur cost.
* Use synthetic data for practice, and test agents with a user who has restricted access.

## Permissions

### Fabric core labs

| Task                                                          | Minimum requirement                                                      |
|---------------------------------------------------------------|--------------------------------------------------------------------------|
| Create and run the Lakehouse, pipelines, notebooks, Warehouse | Workspace Contributor, Member, or Admin                                  |
| Read data through the SQL analytics endpoint                  | Workspace Viewer, or item permission with read access                    |
| Connect the workspace to Git                                  | Workspace Admin                                                          |
| Use an on-premises source                                     | Access to the gateway connection, managed outside the workspace          |
| Assign a workspace to a deployment pipeline stage             | Deployment pipeline admin and workspace Admin                            |
| Deploy between stages                                         | Deployment pipeline admin, plus Contributor or higher in both workspaces |

### Fabric Data Agent

The Data Agent runs every query as the signed-in user. It does not need a key or a service account.

| Requirement             | Detail                                                                                                                  |
|-------------------------|-------------------------------------------------------------------------------------------------------------------------|
| Capacity                | Paid F2 or higher, or Power BI Premium P1 or higher with Fabric enabled                                                 |
| Tenant setting          | **Users can use Copilot and other features powered by Azure OpenAI**, at tenant or capacity level                       |
| Cross-geo settings      | Processing and storing outside the capacity region, needed when the capacity is outside the US and the EU data boundary |
| Create or edit an agent | Workspace Contributor, Member, or Admin, and read access to each data source                                            |
| Ask questions           | Access to the published agent, and read access to its sources                                                           |

A Fabric administrator changes tenant settings, and a change can take up to one hour to apply. For a Warehouse source, read access means `SELECT` on the tables the agent uses. Row-level and column-level security still apply. For a Power BI semantic model, Read permission on the model is enough.

### Fabric IQ connection from Foundry

* The Data Agent is published and returns correct answers in Fabric.
* Fabric and Foundry are in the same tenant, and you sign in to both with the same account.
* The Data Agent and its data sources are on capacities in the same region.
* The workspace is in a region that supports all Fabric workloads, not only Power BI.
* You hold the **Foundry Project Manager** role on the project to create the connection.
* The developer, the agent's runtime identity, and each user who signs in hold **Foundry User** on the project.
* Each person who asks questions has access in Fabric to the published Data Agent and its data.

The connection uses delegated sign-in. Fabric applies the permissions of the person who asks, so two people can receive different results from the same agent.

### Microsoft Foundry roles to create, modify, and run

| Task                                         | Role                                                                         |
|----------------------------------------------|------------------------------------------------------------------------------|
| Create a Foundry resource or project         | Foundry Account Owner or Foundry Owner; Azure Owner or Contributor also work |
| Deploy, change, or delete a model deployment | Foundry Account Owner or Foundry Owner; Azure Owner or Contributor also work |
| Call a deployed model                        | Foundry User                                                                 |
| Build, modify, and test an agent             | Foundry User on the project                                                  |
| Create the Fabric IQ connection              | Foundry Project Manager                                                      |
| Publish an agent                             | Foundry Project Manager or Foundry Owner                                     |
| Give teammates the Foundry User role         | Foundry Project Manager, Foundry Account Owner, or Foundry Owner             |
| Call a finished agent without editing it     | Foundry Agent Consumer                                                       |
| See quota and usage                          | Cognitive Services Usages Reader at subscription scope                       |

Keep these points in mind:

* Foundry User and Foundry Project Manager cannot deploy models. Ask for an existing deployment if you hold only those roles.
* Azure Owner or Contributor on the subscription is not enough to build agents. You also need Foundry User. The portal adds it when you create the project there and are allowed to assign roles.
* The project's managed identity needs Foundry User on the Foundry resource.
* The roles were named Azure AI User, Azure AI Project Manager, Azure AI Account Owner, and Azure AI Owner until recently, and you might still see those names.
* Do not use the Azure AI Developer role or the Cognitive Services roles for Foundry projects.
* Model deployments also need quota in the chosen region.

### Checklist before a demo

1. Open the workspace and confirm your role is Contributor or higher, or Admin if you show Git.
2. Confirm the capacity is paid, running, and large enough for Spark and AI calls.
3. Ask the Fabric administrator to confirm the Copilot and Azure OpenAI tenant setting at least one hour ahead.
4. Open the Data Agent, ask the benchmark question, and compare the answer with SQL.
5. Publish the Data Agent and confirm that it appears in the OneLake catalog.
6. In Foundry, confirm the project, a working model deployment, and your roles.
7. Run the Foundry agent once and confirm in the trace that the Fabric IQ tool was called.
8. Repeat the agent test with a user who has restricted access.

## Microsoft references

* [What is Copy job in Data Factory](https://learn.microsoft.com/en-us/fabric/data-factory/what-is-copy-job)
* [Change data capture in Copy job](https://learn.microsoft.com/en-us/fabric/data-factory/cdc-copy-job)
* [Configure Lakehouse in a copy activity](https://learn.microsoft.com/en-us/fabric/data-factory/connector-lakehouse-copy-activity)
* [Stored procedure activity](https://learn.microsoft.com/en-us/fabric/data-factory/stored-procedure-activity)
* [Access on-premises data sources in Data Factory](https://learn.microsoft.com/en-us/fabric/data-factory/how-to-access-on-premises-data)
* [Create a OneDrive or SharePoint shortcut](https://learn.microsoft.com/en-us/fabric/onelake/shortcuts/create-onedrive-sharepoint-shortcut)
* [SharePoint Online List connector overview](https://learn.microsoft.com/en-us/fabric/data-factory/connector-sharepoint-online-list-overview)
* [Link your Dataverse environment to Microsoft Fabric](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/azure-synapse-link-view-in-fabric)
* [Mirroring in Fabric](https://learn.microsoft.com/en-us/fabric/mirroring/overview)
* [AI Functions overview](https://learn.microsoft.com/en-us/fabric/data-science/ai-functions/overview)
* [Roles in workspaces in Microsoft Fabric](https://learn.microsoft.com/en-us/fabric/fundamentals/roles-workspaces)
* [Create a Fabric data agent](https://learn.microsoft.com/en-us/fabric/data-science/how-to-create-data-agent)
* [Fabric data agent tenant settings](https://learn.microsoft.com/en-us/fabric/data-science/data-agent-tenant-settings)
* [Fabric data agent sharing and permission management](https://learn.microsoft.com/en-us/fabric/data-science/data-agent-sharing)
* [Consume a Fabric data agent from Microsoft Foundry through Fabric IQ](https://learn.microsoft.com/en-us/fabric/data-science/data-agent-foundry-fabric-iq)
* [Connect agents to Microsoft Fabric with Fabric IQ](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/fabric-iq)
* [Role-based access control for Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/rbac-foundry)
