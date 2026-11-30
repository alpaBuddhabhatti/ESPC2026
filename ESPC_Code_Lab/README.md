---
title: ESPC Code Lab
description: Workshop labs, Fabric code, data, and Foundry setup resources
---

## Start here — attendee execution order (30 November update)

**New attendee? [START HERE — download, import, configure and run the labs](START_HERE.md).**


Download the repository using **Code > Download ZIP** on the [repository home](https://github.com/alpaBuddhabhatti/ESPC2026), extract the outer ZIP, and open this README. Keep the individual pipeline ZIPs intact for Fabric import.

**Core route:** Lab 0 → Lab 1 → Lab 2 → Lab 3 → Lab 4 → Lab 5 → Lab 6. Lab 3B is optional and may be completed between Labs 3 and 4 if AI access is available. Complete and record the clean snapshot benchmark before attempting Lab 2.1. Lab 2.1 is an advanced extension; after it, refresh Silver, Gold and Warehouse copies and revalidate the agents against current data. Do not compare changed data to the original snapshot benchmark.

| Checkpoint | Action |
|---|---|
| Lab 1 | Upload 11 operational CSVs plus `ingestion_config.csv` to Files/source/retail. The Lab 3B feedback CSV is in [data/lab_03b](data/lab_03b/); keep feedback and incremental files separate. |
| Lab 2 setup | Import and attach nb_espc26_retail_bronze_setup; run once. It populates config.ingestion_sources from the CSV (13 rows, 11 active) and creates audit tables. No manual INSERT is needed. |
| Lab 2 pipeline | Import the individual pipeline ZIP; rebind every source and destination, including audit activities, to your own DEV resources. Validate before running. |
| Lab 3 | Run the Silver notebook after all 11 Bronze tables reconcile. |
| Lab 4 | Run operational Gold, then materialise Warehouse tables once and compare SQL results. |
| Lab 5 | Publish the Data Agent, then configure Foundry if eligible. |
| Lab 6 | Deploy definitions to TEST only with approval; rebind, prepare target data and validate separately. |

Do not proceed past a failed required checkpoint. Record optional features as blocked or not run. The templates remain unverified in a clean attendee workspace.

## Import rule

Fabric generates resource and connection IDs. Select your own resources in the portal; do not edit GUIDs in JSON. Import notebooks and attach your default Lakehouse before running. Import pipeline ZIPs into blank pipelines and check each activity binding, not just the template parameter.

## Contents

* `labs`: Attendee lab guides, Lab 0 through Lab 6
* `notebooks`: Five notebooks used by the Bronze, Silver, Gold, and AI labs
* `sql`: Warehouse materialisation and benchmark queries
* `data`: Synthetic retail source files and incremental files
* `pipeline_templates`: Three existing Fabric pipeline template exports
* `foundry`: [Foundry agent setup and test](foundry/agent-setup.md)
* [Fabric portal Git and deployment guide](CICD-Fabric-Portal-Steps.md): Lab 6 versioning, manual promotion, validation steps, portal limits, and a Fabric CLI alternative
* [Production notes, tips, and permissions](Production-Notes-and-Permissions.md): load patterns beyond the labs, other source types, tips for each lab, optimization points, and the access needed for Fabric, Data Agent, Fabric IQ, and Foundry
* [EXPECTED RESULTS.md](EXPECTED%20RESULTS.md): data expectations referenced by the labs
* [Metadata and Pipeline Audit Contract.md](Metadata%20and%20Pipeline%20Audit%20Contract.md): ingestion configuration and audit reference
* [Optional audit workbook](Optional_Resources/WORKSHOP_EXECUTION_AUDIT.xlsx): instructor testing and optional detailed result tracking; **not required for Lab 0**

Use your own Fabric workspace and resources. Attach the notebooks to your
own Lakehouse and configure your own connections.

## Labs

1. [Lab 0: Create DEV, TST and PRD workspaces](labs/Lab-00-Environment-Setup.md) — use DEV for the core labs; leave TST and PRD empty until the deployment exercise (PRD remains reserved).
2. [Lab 1: Fabric foundation](labs/Lab-01-Fabric-Foundation.md)
3. [Lab 2: Bronze ingestion](labs/Lab-02-Bronze-Ingestion.md)
4. [Lab 3: Silver transformation](labs/Lab-03-Silver-Transformation.md)
5. [Lab 3B: AI Functions (optional)](labs/Lab-03B-AI-Functions.md)
6. [Lab 4: Gold analytics](labs/Lab-04-Gold-Analytics.md)
7. [Lab 5: AI experience](labs/Lab-05-AI-Experience.md)
8. [Lab 6: End-to-end validation](labs/Lab-06-End-to-End-Validation.md)

**Optional extension after the core route:** [Lab 2.1: Incremental retail](labs/Lab-02_1-Incremental-Retail.md).

The architecture diagrams that the labs refer to are in the workshop
presentation.

## Pipeline template limitations

The 30 November DEV Git definitions were reviewed separately from the attendee ZIPs. Lab 2.1 uses config.ingestion_sources_incremental and discovers CSV files by folder; the Bronze setup notebook does not create that separate table. Follow Lab 2.1's configuration instructions only after the baseline. The supplied ZIPs remain unchanged and require verification.

The pipeline templates have not been validated by import and execution in a
clean attendee workspace. They contain references to the original DEV
environment and must be reviewed and rebound before use or distribution.
The incremental parent export predates the verified live Silver, Gold, and AI
activities; configure those activities separately and validate the result.
The templates are not a completed CI/CD deployment.

## Foundry

The workshop agent was configured in the Foundry portal. An export of its
actual definition is not included. The setup guide provides the documented
configuration and test prompt, not a deployable agent definition.

## Validation status

The notebooks and SQL are copied from the workshop package. The complete
package has not been rehearsed in a clean attendee environment. In the
workshop environment, a DEV-to-TST deployment reported success. Test
notebook defaults and the Data Agent's Warehouse reference point to Test.
Six pipeline activity sources still referred to DEV after deployment and
were corrected in Test. The eleven operational CSV files and
`ingestion_config.csv` were uploaded to the Test Lakehouse. The Test
Warehouse already contained Gold table definitions; their data was not
verified. Do not rerun the first-run Warehouse materialization script over
those tables. In Test, the setup notebook and the initial ingestion pipeline
`pl_espc26_ingest_retail` were then run once. All eleven Bronze tables match
the expected Bronze row counts, carry lineage values, and have matching success and
count audit records. Silver, Gold, AI enrichment, the Warehouse, the Data
Agent, and the incremental pipelines have not been run or verified in Test.
Portal deployment is manual and does not establish automated CI/CD.


## Optional additional scenarios

After the core workshop, follow [Additional Labs](Additional_Labs/README.md) for metadata-driven store expenses (full and incremental) and a focused retail Data Agent. These are separate from the core route.
