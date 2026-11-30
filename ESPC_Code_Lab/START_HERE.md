# START HERE — ESPC 2026 hands-on workshop

Building an AI-Ready Analytics Platform with Microsoft Fabric and Foundry

This is the attendee quick-start guide. Follow the linked labs for detailed instructions and verification. Use your own DEV workspace throughout. No Azure DevOps access, Git integration or manual GUID editing is required for the core route.

## 1. Download the materials

1. Open [the repository](https://github.com/alpaBuddhabhatti/ESPC2026).
2. Select **Code > Download ZIP** and extract the outer ZIP locally.
3. Open ESPC_Code_Lab. Keep the individual ZIPs inside pipeline_templates compressed. Do not import the entire repository ZIP into Fabric.

## 2. Create your environment

Follow [Lab 0](labs/Lab-00-Environment-Setup.md) and [Lab 1](labs/Lab-01-Fabric-Foundation.md).

- In Lab 0, create `ESPC26_Retail_AI_DEV_<suffix>`, `ESPC26_Retail_AI_TST_<suffix>` and `ESPC26_Retail_AI_PRD_<suffix>` on an approved Fabric capacity, using the same suffix. Leave TST and PRD empty; use DEV for the core labs.
- Create Lakehouse `lh_espc26_retail` with schemas enabled, and Warehouse `wh_espc26_retail`.
- Create bronze, silver, gold and quarantine schemas in the Lakehouse.
- Under Files, create source/retail. Upload these 12 CSVs from [data](data/):

| Operational CSVs | Configuration |
|---|---|
| orders, order_items, products, customers, stores, inventory, returns, return_items, refunds, inventory_adjustments, campaigns (each .csv) | ingestion_config.csv |

Do not upload [Lab 3B's feedback CSV](data/lab_03b/customer_feedback.csv), or incremental files at this stage. The Bronze metadata input is **`ingestion_config.csv`**. Verify all 12 files are visible.

## 3. Create your connection and initialise metadata

Follow [Lab 2](labs/Lab-02-Bronze-Ingestion.md).

1. Fabric Settings > Manage connections and gateways > New connection > Lakehouse. Name it `ESPC26_RetailLakehouse_Conn_<suffix>`. Use your own OAuth 2.0 credentials, Organizational privacy and the options in Lab 2. Confirm Online.
2. In your workspace select More (...) > Import > Notebook > From this computer > Upload. Choose [nb_espc26_retail_bronze_setup.ipynb](notebooks/nb_espc26_retail_bronze_setup.ipynb).
3. Open the notebook, select Add data items > From OneLake catalog, choose your own Lakehouse and set it as default using its More options menu.
4. Confirm the configuration CSV is present, then Run all once. Stop on errors.

The notebook creates and populates config.ingestion_sources (13 rows, 11 active CSV sources, 2 inactive examples), audit.ingestion_runs and audit.ingestion_counts. No manual INSERT is required for the initial load. Do not use the setup notebook to reset an existing environment.

## 4. Import and run the initial pipeline

1. Create a blank Data pipeline named `pl_espc26_ingest_retail`.
2. Home ribbon > Import > select [pl_espc26_ingest_retail.zip](pipeline_templates/pl_espc26_ingest_retail.zip). Select your own online connection and Lakehouse in the template prompts.
3. Verify every activity binding below, even if the import prompt was completed. Select your own resources in the portal; Fabric generates the IDs. Do not manually edit GUIDs.

| Activity | Where to verify |
|---|---|
| ReadConfig | Settings; connection, workspace, Lakehouse, query, First row only off |
| CopyCsvToBronze | Source and Destination |
| WriteSuccessCounts | Source and Destination |
| WriteSuccessAudit | Source and Destination |
| WriteCopyFailureLog | Source and Destination |
| WriteCountFailureLog | Source and Destination |

The five Copy activities are inside ForEachSource. Preserve dynamic expressions, mappings and dependency conditions. See Lab 2 for the exact query and activity settings. If an obsolete disconnected PromoteStagedToBronze activity is present, follow Lab 2. If you cannot verify a binding, stop rather than run against another workspace.

4. Validate, save and run once. Monitor Output, not repeated runs. Check successful copies, audit records and populated lineage fields.

| Bronze table | Expected rows |
|---|---:|
| orders | 120 |
| order_items | 120 |
| customers | 60 |
| products | 4 |
| stores | 3 |
| inventory | 6 |
| returns | 2 |
| return_items | 2 |
| refunds | 2 |
| inventory_adjustments | 1 |
| campaigns | 1 |
| Total | 321 |

Replay and controlled failure exercises are optional. Never rerun full load after incremental changes; eligible full loads replace data and schema.

## 5. Continue in order

For each imported notebook, attach your own default Lakehouse before running. Run one at a time and verify outputs before continuing.

| Lab | File / action |
|---|---|
| [3 — Silver](labs/Lab-03-Silver-Transformation.md) | Import and run [Silver notebook](notebooks/nb_espc26_silver_metadata.ipynb); check quality gates. |
| [3B — Optional AI](labs/Lab-03B-AI-Functions.md) | Download [customer_feedback.csv](data/lab_03b/customer_feedback.csv) from its separate GitHub folder and upload the CSV to Files/source/retail, import and run [AI enrichment notebook](notebooks/nb_espc26_ai_enrichment.ipynb) if available. |
| [4 — Gold](labs/Lab-04-Gold-Analytics.md) | Import and run [Gold notebook](notebooks/nb_espc26_silver_to_gold.ipynb). |
| Lab 4 optional feedback | Import and run [feedback Gold notebook](notebooks/nb_espc26_feedback_to_gold.ipynb) only after current AI enrichment succeeds. |
| Lab 4 Warehouse | Open your Warehouse > New SQL query; execute [warehouse_materialise.sql](sql/warehouse_materialise.sql) for initial creation only, after Lakehouse SQL endpoint sync. |
| Lab 4 validation | Run [benchmark.sql](sql/benchmark.sql) on Lakehouse SQL endpoint and Warehouse; reconcile. |
| [5A — Fabric Data Agent](labs/Lab-05-AI-Experience.md) | Create agent, select your own Warehouse Gold tables, configure instructions, test and publish. |
| [5B — Foundry](labs/Lab-05-AI-Experience.md) | Create agent with approved model, connect published Data Agent using supported Fabric IQ tool, test against SQL. |
| [6 — End-to-end](labs/Lab-06-End-to-End-Validation.md) | Validate source-to-Gold and available AI evidence; optional deployment exercise. |
| [2.1 — Optional incremental](labs/Lab-02_1-Incremental-Retail.md) | Only after baseline; follow separate configuration and child-before-parent import steps. |

Baseline Electronics net revenue before refunds: September 2025 GBP 981,000; September 2026 GBP 585,000; decline 40.4% rounded. Warehouse copies do not automatically refresh when Gold changes. The first-run CTAS script is not a refresh script.

## 6. Troubleshooting and completion

| Problem | Check |
|---|---|
| Notebook cannot find files or tables | Own default Lakehouse, exact folder path, previous cell outputs |
| Connection offline | Own OAuth credentials, permissions and sign-in |
| Pipeline references another workspace | Rebind every affected activity before running |
| Lookup cannot see metadata | Setup succeeded; SQL endpoint synchronization; correct connection |
| Gold absent in Warehouse | Gold notebook success, SQL endpoint sync, initial materialisation |
| AI unavailable | Record blocked; continue core SQL validation |
| Pipeline fails | Inspect Output and audit; do not blindly retry |

Record or review actual results at each checkpoint. The [audit workbook](Optional_Resources/WORKSHOP_EXECUTION_AUDIT.xlsx) is optional and not needed to start. Use [README](README.md) for all resources and [expected results](EXPECTED%20RESULTS.md) for validation.

**Validation boundary:** Existing attendee pipeline ZIPs have not been verified by import and end-to-end execution in a clean attendee workspace. The latest DEV definitions and older ZIPs may differ. The incremental configuration SQL has not been executed in Fabric. Do not treat this guide as evidence of a successful live test.


## Optional additional scenarios

After the core workshop, follow [Additional Labs](Additional_Labs/README.md) for metadata-driven store expenses (full and incremental) and a focused retail Data Agent. These are separate from the core route.
