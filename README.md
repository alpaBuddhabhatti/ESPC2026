# Building an AI-Ready Analytics Platform with Microsoft Fabric

**ESPC 2026 | Hands-on tutorial | 30 November 2026**

Welcome to the companion repository for **Building an AI-Ready Analytics Platform with Microsoft Fabric** at ESPC 2026.

This tutorial explores how to build an end-to-end analytics platform with Microsoft Fabric and extend trusted analytics data into AI-powered experiences. The session is hands-on: attendees will follow guided exercises in **their own Microsoft Fabric and Azure environments**.

## Attendee index — start here

Open the resources below directly from GitHub. Follow the numbered labs in order; optional exercises can be skipped. For the latest execution steps, use the linked Markdown labs rather than older supplementary documents.

| Resource | Link / purpose |
| --- | --- |
| [Start here](ESPC_Code_Lab/START_HERE.md) | Attendee instructions |
| [Presentation (PPT)](Docs/ESPC%202026%20_%20Building%20an%20AI-Ready%20Analytics%20Platform%20with%20Microsoft%20Fabric%20and%20Foundry.pptx) | Workshop slides |
| [Prerequisites](Docs/ESPC2026_Attendee_Prerequisites.docx) | Access and environment requirements |
| [Sample data](ESPC_Code_Lab/data) | Retail CSVs, incremental files and feedback |
| [Notebooks](ESPC_Code_Lab/notebooks) | Bronze setup, Silver and AI enrichment |
| [Pipeline templates](ESPC_Code_Lab/pipeline_templates) | Full and incremental ingestion |
| [SQL scripts](ESPC_Code_Lab/sql) | Warehouse Gold and benchmark queries |
| [Data Agent prompts](Docs/ESPC2026_Fabric_Data_Agent_Prompts.txt) | Supplementary prompts |
| [Foundry prompts](Docs/ESPC2026_Microsoft_Foundry_Prompts.txt) | Supplementary prompts |
| [Workshop Q&A](WORKSHOP_QA.md) | Questions, answers and references |
| [Useful learning resources](USEFUL_RESOURCES.md) | Public Fabric, Data Agent and AI articles |
| [Additional labs](ESPC_Code_Lab/Additional_Labs/README.md) | Optional practice |
| [CI/CD guide](ESPC_Code_Lab/CICD-Fabric-Portal-Steps.md) | Separate optional deployment exercise |
| [Production notes](ESPC_Code_Lab/Production-Notes-and-Permissions.md) | Permissions and implementation considerations |
| [Integration reference](Docs/ESPC2026_Fabric_Foundry_Integration_and_Best_Practices.docx) | Supplementary integration guidance |

## Lab index — follow in order

| Lab | Instructions | Outcome |
| --- | --- | --- |
| 0 | [Open Lab 0](ESPC_Code_Lab/labs/Lab-00-Environment-Setup.md) | Create DEV, TST and PRD workspaces |
| 1 | [Open Lab 1](ESPC_Code_Lab/labs/Lab-01-Fabric-Foundation.md) | Prepare Lakehouse and source files |
| 2 | [Open Lab 2](ESPC_Code_Lab/labs/Lab-02-Bronze-Ingestion.md) | Full Bronze ingestion |
| 2.1 (optional) | [Open Lab 2.1 (optional)](ESPC_Code_Lab/labs/Lab-02_1-Incremental-Retail.md) | Incremental Bronze ingestion only |
| 3 | [Open Lab 3](ESPC_Code_Lab/labs/Lab-03-Silver-Transformation.md) | Standardise and validate Silver |
| 3B (optional) | [Open Lab 3B (optional)](ESPC_Code_Lab/labs/Lab-03B-AI-Functions.md) | Enrich customer feedback |
| 4 | [Open Lab 4](ESPC_Code_Lab/labs/Lab-04-Gold-Analytics.md) | Build Gold directly in Warehouse |
| 4.1 | [SQL sales investigation](ESPC_Code_Lab/labs/Lab-04_1-SQL-Sales-Investigation.md) | Investigate the decline using SQL before AI |
| 5 | [Open Lab 5](ESPC_Code_Lab/labs/Lab-05-AI-Experience.md) | Create and test Fabric Data Agent, with optional feedback |
| 6 | [Open Lab 6](ESPC_Code_Lab/labs/Lab-06-End-to-End-Validation.md) | Connect Foundry via Fabric IQ and investigate why sales are down |

## Platform overview

Microsoft Fabric is a unified SaaS analytics platform bringing together data integration, analytics, databases, real-time intelligence, business intelligence and AI capabilities, supported by OneLake, security and governance. Fabric Data Factory is distinct from Azure Data Factory. Data Engineering and Data Warehouse are distinct Fabric experiences.

Microsoft Foundry is an Azure platform for building and managing AI applications and agents using models, tools, knowledge, evaluation and monitoring. In this workshop, Foundry connects to governed Fabric analytics through Fabric IQ and a published Fabric Data Agent.

## What you will learn

1. Design an AI-ready analytics platform using Microsoft Fabric.
2. Build metadata-driven initial and incremental ingestion pipelines.
3. Implement Bronze and Silver in the Lakehouse, and build Gold directly in the Warehouse.
4. Enrich customer feedback using AI Functions and serve curated data through a Warehouse.
5. Configure a Fabric Data Agent and connect it to Microsoft Foundry through Fabric IQ.
6. Explore Git integration and manual DEV-to-TEST deployment and validation.

## Who should attend?

A basic understanding of data engineering or analytics concepts such as ingestion, transformation and SQL is helpful. **Previous Microsoft Fabric experience is not required.** Basic Python familiarity may help with notebook exercises, but guided materials are included.

## Before you attend: bring your own environment

**ESPC is not providing a shared Fabric or Azure lab environment for this tutorial.** Please arrange access to your own services and test them **before 30 November**.

| Service / tool | What you need to check |
| --- | --- |
| **Microsoft Fabric** | An active Fabric Trial or suitable paid Fabric capacity, with a workspace assigned to it. Verify that your capacity and tenant settings support the planned features. |
| **Workspace permissions** | Sufficient rights to create, edit and run Lakehouses, Data Factory pipelines, Notebooks and Warehouses. Workspace **Contributor or higher** is generally appropriate for core labs, subject to tenant and item-level controls. |
| **Lakehouse / OneLake** | Permission to upload sample files, create tables and read/write the lab data. |
| **Data Factory pipelines** | Permission to create connections and run pipelines. Some connectors may require additional approval. |
| **Spark notebooks** | Permission and available capacity to start Spark sessions and execute notebooks. |
| **Warehouse** | Permission to create and query a Warehouse and run the provided SQL scripts. |
| **Fabric Data Agent** | Confirm tenant, region, capacity and permissions. Foundry integration through Fabric IQ requires eligible paid capacity; do not assume a Fabric trial supports this integration. |
| **Fabric Copilot** | Check whether Copilot is enabled and supported in your tenant/capacity. Copilot-dependent activities may be demonstrated if it is unavailable to attendees. |
| **Azure subscription** | An active subscription you are authorised to use for workshop exercises; organisational policies may restrict resource creation. |
| **Microsoft Foundry** | Access to a Foundry project and a usable model deployment, with appropriate project/resource permissions, supported region and sufficient quota. Your administrator may need to provision these in advance. |
| **GitHub / Azure DevOps Git integration** | Access to GitHub or Azure DevOps and permission to connect Fabric to a repository, if participating in the Git exercise. Organisational tenant settings may restrict this. |
| **Browser and laptop** | Bring your laptop with an up-to-date Microsoft Edge or Google Chrome browser. Visual Studio Code is optional. |

**Cost note:** Fabric trials have eligibility and duration limits. Azure resources and AI model usage may incur charges. Check your organisation's policies, subscription budget and quotas. Do not activate a time-limited trial too early.

## Five-minute readiness check

Before starting the labs, confirm that you can:

- [ ] Sign in to [Microsoft Fabric](https://app.fabric.microsoft.com/) and open a workspace backed by an appropriate capacity.
- [ ] Create a **Lakehouse** and upload a small test CSV file.
- [ ] Create and run a **Notebook** with a simple Spark statement.
- [ ] Create or open a **Data Factory pipeline** and access the pipeline editor.
- [ ] Create or open a **Warehouse** and execute a simple SQL query.
- [ ] Confirm whether **Data Agents** and **Copilot** are available in your tenant.
- [ ] Sign in to [Microsoft Foundry](https://ai.azure.com/) and verify project access and a usable model deployment.
- [ ] Access [GitHub](https://github.com/) or [Azure DevOps](https://dev.azure.com/) and check whether Fabric Git integration is permitted if you plan to complete that exercise.
- [ ] Confirm your laptop can access the workshop repository: <https://github.com/alpaBuddhabhatti/ESPC2026/>.

If any of these checks fail, contact your organisation's Fabric or Azure administrator **before the tutorial**. Feature-specific exercises may have alternate guided or demonstration paths.

## Workshop scenario

**Scenario:** Maya, a retail director, asks why Electronics sales are down. Build a trusted analytics foundation, investigate sales, inventory and refunds, and use AI to explain the evidence. The baseline compares September 2025 (£981,000) with September 2026 (£585,000), a 40.4% decline in discount-adjusted line sales before refunds. Supporting evidence does not by itself establish causation.

## Workshop materials checklist

The prepared workshop materials contain:

- **Sample datasets** — synthetic retail data for the hands-on exercises.
- **Notebooks** — guided Bronze, Silver and AI enrichment examples.
- **SQL scripts** — Warehouse objects and analytical queries.
- **Pipeline examples and metadata** — reusable ingestion patterns.
- **AI examples** — Data Agent and Foundry configuration, prompts and guidance.
- **Lab documentation** — step-by-step instructions, expected outcomes and troubleshooting.
- **Presentation slides** — tutorial PowerPoint and supporting architecture diagrams.

Most activities run in browser-based Microsoft services. 

## Scope and limitations

This is a practical introduction to an AI-ready Fabric architecture. The tutorial **does not** cover Azure tenant setup, advanced Power BI modelling, real-time streaming architecture, enterprise networking, a full Microsoft Purview governance rollout, legacy platform migrations or advanced DevOps automation beyond introductory CI/CD concepts.

The supplementary beginner guide covers Foundry project creation and model deployment where permissions allow. 

The complete package has not been validated end to end in a clean attendee environment. Pipeline connections must be rebound; the proposed Warehouse refresh SQL requires live validation. Manual deployment is not automated CI/CD.

Because each attendee uses their own environment, feature availability and permissions may differ. We will use synthetic datasets rather than confidential organisational data.

## Useful links

- [Microsoft Fabric](https://app.fabric.microsoft.com/)
- [Microsoft Fabric documentation](https://learn.microsoft.com/fabric/)
- [What is Microsoft Fabric?](https://learn.microsoft.com/en-us/fabric/fundamentals/microsoft-fabric-overview)
- [Microsoft Foundry](https://ai.azure.com/)
- [Microsoft Foundry documentation](https://learn.microsoft.com/en-us/azure/foundry/)
- [What is Microsoft Foundry?](https://learn.microsoft.com/en-us/azure/foundry/what-is-foundry)
- [Workshop repository](https://github.com/alpaBuddhabhatti/ESPC2026/)

## Questions and updates

Use the lab instructions and expected results to follow the exercises. For issues with your own tenant, capacity, subscription or permissions, contact your organisation's administrator ahead of the session.

---

*ESPC 2026 — Building an AI-Ready Analytics Platform with Microsoft Fabric.*


## Workshop questions and answers

[Explore Fabric storage, data engineering and Foundry questions](WORKSHOP_QA.md).
