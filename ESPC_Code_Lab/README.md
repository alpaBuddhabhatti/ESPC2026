---
title: ESPC Code Lab
description: Workshop labs, Fabric code, data, and Foundry setup resources
---

## Contents

* `labs`: Attendee lab guides, Lab 0 through Lab 6
* `notebooks`: Five notebooks used by the Bronze, Silver, Gold, and AI labs
* `sql`: Warehouse materialisation and benchmark queries
* `data`: Synthetic retail source files, incremental files, and manifest
* `pipeline_templates`: Three existing Fabric pipeline template exports
* `foundry`: [Foundry agent setup and test](foundry/agent-setup.md)
* [Fabric portal Git and deployment guide](CICD-Fabric-Portal-Steps.md): Lab 6 versioning, manual promotion, validation steps, portal limits, and a Fabric CLI alternative
* [Production notes, tips, and permissions](Production-Notes-and-Permissions.md): load patterns beyond the labs, other source types, tips for each lab, optimization points, and the access needed for Fabric, Data Agent, Fabric IQ, and Foundry
* [EXPECTED RESULTS.md](EXPECTED%20RESULTS.md): data expectations referenced by the labs
* [Metadata and Pipeline Audit Contract.md](Metadata%20and%20Pipeline%20Audit%20Contract.md): ingestion configuration and audit reference
* `WORKSHOP_EXECUTION_AUDIT.xlsx`: step, pipeline, and result audit workbook

Use your own Fabric workspace and resources. Attach the notebooks to your
own Lakehouse and configure your own connections.

## Labs

1. [Lab 0: Environment setup](labs/Lab-00-Environment-Setup.md)
2. [Lab 1: Fabric foundation](labs/Lab-01-Fabric-Foundation.md)
3. [Lab 2: Bronze ingestion](labs/Lab-02-Bronze-Ingestion.md)
4. [Lab 2.1: Incremental retail](labs/Lab-02_1-Incremental-Retail.md)
5. [Lab 3: Silver transformation](labs/Lab-03-Silver-Transformation.md)
6. [Lab 3B: AI Functions](labs/Lab-03B-AI-Functions.md)
7. [Lab 4: Gold analytics](labs/Lab-04-Gold-Analytics.md)
8. [Lab 5: AI experience](labs/Lab-05-AI-Experience.md)
9. [Lab 6: End-to-end validation](labs/Lab-06-End-to-End-Validation.md)

The architecture diagrams that the labs refer to are in the workshop
presentation.

## Pipeline template limitations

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
the manifest row counts, carry lineage values, and have matching success and
count audit records. Silver, Gold, AI enrichment, the Warehouse, the Data
Agent, and the incremental pipelines have not been run or verified in Test.
Portal deployment is manual and does not establish automated CI/CD.
