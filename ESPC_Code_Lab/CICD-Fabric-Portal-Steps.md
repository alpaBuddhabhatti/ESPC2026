---
title: ESPC Lab 6 - Fabric Git and Deployment Pipeline
description: Version the retail solution, manually promote definitions from development to test, and know the portal limits and the CLI alternative
author: Alpa Buddhabhatti
ms.date: 2026-11-28
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Azure DevOps
  - Git
  - deployment pipelines
  - Fabric CLI
estimated_reading_time: 22
---

## What you will do

Use the Fabric and Azure DevOps portals to version the retail solution and
manually promote approved Fabric items from Development to Test. Then check
the deployment and record which functional tests have or have not run.

```text
DEV workspace --commit--> Azure DevOps Git repository
       |
       +--manual Fabric deployment--> TST workspace --approved validation
```

Git stores supported item definitions and their history. A Fabric deployment
pipeline promotes supported workspace items between stages. In this exercise
the deployment is **manual**: a Git commit does not automatically trigger
deployment or tests. Automated CI/CD needs a separate configured and tested
automation workflow.

Sections 1-7 use the portal. Section 8 lists what the portal route does not
do, and section 9 gives a Fabric CLI alternative for the Test preparation
steps.

> [!IMPORTANT]
> A successful deployment is not proof that data, connections, notebook
> bindings, Warehouse results, or the AI agent work in Test. Do not deploy to
> Production in this exercise.

## Before you begin

* Complete the DEV parts of [Labs 0-5](labs/Lab-00-Environment-Setup.md).
* Use your own `ESPC26_Retail_AI_DEV_<suffix>` workspace and an approved
  `ESPC26_Retail_AI_TST_<suffix>` workspace on suitable Fabric capacity.
  `<suffix>` is your unique workshop identifier.
* You need a Fabric license and permissions to use the capacity, administer
  the workspace when connecting Git, create or access the deployment
  pipeline, and deploy to both workspaces. Confirm the Git integration and
  deployment pipeline tenant settings apply to you.
* Use an approved Azure DevOps organization, project, Git repository, branch,
  and folder with the necessary read and write permissions. Your Azure
  DevOps account must be associated with the Fabric user.
* Review the Test workspace and obtain approval before deploying to it.
  Deploying can overwrite paired item definitions. Workspace assignment can
  pair existing items, so use an empty, dedicated Test workspace when
  possible. Do not use shared or production data for this exercise.
* Allow time and capacity for validation. Running notebooks, pipelines, or
  queries may consume capacity and modify data.

The deployment pipeline is different from the Data Factory ingestion
pipeline used in Lab 2: one promotes definitions; the other processes data.
The new Fabric deployment-pipeline interface is in preview, so labels may
vary. These steps use the new interface where available.

## 1. Prepare Azure DevOps

If an approved organization and repository already exist, use them and skip
creation. Do not create another organization unnecessarily.

1. Sign in to [Azure DevOps](https://dev.azure.com/) and open your approved
   organization.
2. Create or select your workshop project, for example `espc`, and open
   **Repos** > **Files**. Select your approved repository and branch.
3. Decide on a dedicated folder, or use the repository root if approved.
   Record the organization, project, repository, branch, and folder. Check
   the chosen location for existing content before connecting.
4. Confirm the organization geography and workspace capacity geography
   comply with your organization's policy. Cross-geography Azure DevOps Git
   operations require the applicable Fabric tenant setting to allow them.
   Do not change tenant or capacity settings without authorization.

If you must create an organization or repository, follow your organization's
approval and naming policies. Organization creation can involve account or
billing decisions; the workshop does not require purchasing a subscription.

## 2. Connect DEV to Git

If DEV is already connected, open **Workspace settings** > **Git
integration**, check the connected repository, branch, and folder, and go to
step 5. Do not disconnect or reconnect a working workspace.

1. In Fabric, open your DEV workspace and select **Workspace settings** >
   **Git integration**.
2. Select **Azure DevOps** and connect the approved account. Complete the
   portal authorization if requested.
3. Choose the organization, project, repository, branch, and folder from
   section 1. A blank folder selects the repository root.
4. Select **Connect and sync** only after reviewing the initial sync. When
   one side is empty, Fabric copies from the nonempty side. If both contain
   content, inspect the proposed direction and possible changes first; stop
   if you cannot explain the effect. Do not overwrite another team's work.
5. In DEV, select **Source control** and review the branch and item status.
   In Azure DevOps, open **Repos** > **Files** and confirm that supported
   Fabric definitions appear in the selected folder.

If Fabric reports a region mismatch, check the capacity and Azure DevOps
geographies and your policy. Do not assume a different organization or
tenant setting is required without checking the actual configuration.

## 3. Commit a controlled change

1. In your DEV workspace, open `nb_espc26_silver_to_gold`. Add a short
   Markdown cell such as `ESPC Lab 6 version control check` and save it.
   Do not modify executable cells for this exercise.
2. Return to the workspace and select **Source control** > **Changes**.
   Review the changed item and its differences; investigate any unexpected
   changes or conflicts before continuing.
3. Select only your approved change, enter a commit message such as
   `Add Lab 6 version control note`, and select **Commit**.
4. Open Azure DevOps **Repos** > **Commits** on the connected branch.
   Confirm the commit and record its ID. Confirm that the selected item is
   no longer listed as uncommitted in Fabric.

If there is no eligible change to commit, record the check as not run rather
than committing unrelated changes. Git changes made elsewhere require a
separate, reviewed **Update** to the workspace; a commit alone does not
deploy them to Test.

## 4. Set up the deployment pipeline

If an approved deployment pipeline already contains your DEV and TST
workspaces, open it and check the assignments; skip creation and assignment.

1. Confirm that the dedicated Test workspace exists, is on suitable
   capacity, and contains no unexpected items or data. Create it from
   **Workspaces** > **New workspace** only if authorized and needed.
2. In Fabric, open **Workspaces** > **Deployment pipelines** and select
   **Create pipeline** or **New pipeline**.
3. Enter a name such as `dp_espc26_retail_<suffix>` and select **Next**.
   Configure **Development** and **Test** stages. The default may also
   include Production; remove that stage before creation if you want a
   two-stage workshop pipeline. The stage count and names cannot be changed
   after creation. Select **Create** or **Create and continue**.
4. On Development, select **Add content to this stage**, choose your DEV
   workspace, and select **Assign**.
5. On Test, select **Add content to this stage**, choose your approved TST
   workspace, and select **Assign**. Verify both workspace names.

Assigning an existing workspace can pair items by name and type. Review
pairing and target content before deployment. Do not assign or unassign a
workspace that belongs to another pipeline without authorization. Unassigning
a workspace loses stage deployment history and configured rules.

## 5. Deploy from DEV to TST

1. Open your deployment pipeline and select the **Test** stage. In
   **Deploy from**, select **Development**.
2. Review the item list and select the approved items. Use **Select related**
   where available to include dependencies. Use the flat list view to select
   items across folders if needed. Unsupported items are not deployed.
3. Select **Deploy** to open the review dialog. Confirm the source and
   target, selected items, dependencies, and any replacements. Existing
   paired target definitions can be overwritten; unpaired items can result
   in additional copies. Stop if anything is unexpected.
4. Add a useful note. Check the option to continue after item failures: if
   selected, other items can deploy despite failures, and completed changes
   are not rolled back. Select **Deploy** only when the review is approved.
5. Open **Deployment history** and check the result and item details. Record
   the time, status, selected items, failures, and deployment ID if shown.
6. Open the Test workspace and compare its items with the approved selection.
   A successful operation and item presence are deployment evidence, not a
   functional test.

In the original interface, deployment starts from the source stage instead.
See [Microsoft's deployment instructions](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/deploy-content)
if the interface differs.

## 6. Check Test before running anything

1. Open the Test Lakehouse and inspect its workspace, **Files**, **Tables**,
   and shortcuts. Lakehouse table data and Files folders are not copied by
   deployment. Existing target data may already be present; do not assume
   that a target is empty. Shortcut definitions may be deployed and external
   shortcuts can still point to the original source.
2. Open each deployed notebook and inspect its default Lakehouse and any
   hard-coded workspace IDs, paths, or connections. Confirm the intended
   Test resources, not just the item name. Fabric can automatically bind a
   default Lakehouse to the corresponding target item; do not assume a rule
   or manual rebind is needed.
3. Open each deployed Data Factory pipeline and inspect its activities,
   parameters, sources, destinations, notebook references, and connection
   identity. Confirm the connections are authorized and point to intended
   Test resources. The Git package's pipeline templates contain DEV
   references and have not been validated in a clean workspace.
4. Inspect the Test Warehouse and Data Agent: check their data sources,
   permissions, and available tables. Check whether the Warehouse data was
   populated and refreshed. The separate Foundry agent is not deployed by
   this Fabric pipeline.
5. Record each item as **pass**, **fail**, **blocked**, or **not run**. If
   any target reference or access is uncertain, stop before execution.

Where required and supported, a notebook owner can set a **Default
lakehouse** deployment rule on the Test stage. A rule overrides automatic
binding and takes effect on the next deployment. Review the next deployment
and its overwrite effects first. Do not assume a deployment rule exists for
every Data Factory connection; see
[supported rules](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/create-rules).

### If a notebook needs a different default Lakehouse

Make this change only if target inspection shows it is necessary and your
target workflow permits it. Repeat for each affected notebook:

1. In TST, open the notebook. In its Lakehouse explorer, inspect the
   currently pinned default and identify the workspace that owns it. A
   matching name alone is not enough.
2. Select **Add data items** > **From OneLake catalog** (or **Add
   lakehouse**, depending on the interface). Select
   `lh_espc26_retail` in your **TST** workspace and select **Add**.
3. In the explorer, select the Test Lakehouse's **More options** > **Set
   as default lakehouse**, or pin it if that is the option shown. Restart an
   existing notebook session after changing the default.
4. Verify the default again and review any other attached Lakehouses and
   explicit paths in the code. Changing the default does not fix a
   hard-coded DEV reference. Record the change and recheck after later
   deployments.

Alternatively, an item owner can set a Test-stage default-Lakehouse rule
through **Deployment rules** > the notebook > **Default lakehouse** >
**Add rule**. Select the appropriate source and target; if choosing
**Other**, supply the Test Lakehouse ID, name, and workspace ID. Save the
rule. It applies only on the next approved deployment, which can overwrite
paired target definitions. Do not create a rule when the existing automatic
binding is already correct.

### If a Data Factory connection needs adjustment

1. Open the deployed pipeline in TST without running it. Select each
   activity and inspect its **Source**, **Destination**, **Settings**, and
   parameters as applicable. Expand nested activities, such as a ForEach
   loop. Check the actual Test workspace and Lakehouse IDs, not just names.
2. For a Copy activity using a Lakehouse, inspect both **Source** and
   **Destination**. Verify the connection, selected Lakehouse, folder or
   table, and any dynamic expressions. Inspect notebook activities for their
   referenced notebook and parameters.
3. If an approved target connection is missing, use **Settings** >
   **Manage connections and gateways** > **New connection** and follow the
   Lakehouse connection steps in [Lab 2](labs/Lab-02-Bronze-Ingestion.md),
   selecting your own Test workspace and Lakehouse. Authenticate with an
   authorized identity; do not share credentials.
4. Where permitted, select the approved Test connection and resources in
   each affected activity, save the pipeline, and inspect them again.
   Document dynamic or hard-coded references that cannot be safely
   resolved. Do not run until all sources, sinks, and permissions are checked.
   Notebook activities can run under the pipeline's last-modified user's
   identity; confirm that identity has the required access.

A Lakehouse connection created with **Navigate using full hierarchy** is
not tied to one Lakehouse. Each activity selects its own workspace and
Lakehouse, so an online connection does not prove that an activity reads or
writes Test. Check the selection inside every activity.

In the workshop Test deployment, inspection found DEV references in
**ReadConfig** in all three retail pipelines, **CopyCsvToBronze** inside
the child and initial ingestion pipeline loops, and **Get Metadata** inside
the child pipeline loop. Some other references were correctly remapped to
Test. Your deployment may differ: inspect every activity, including nested
activities, and compare workspace and Lakehouse IDs with your own Test
items. Open source settings and dynamic content, and change an incorrect
reference only through the approved Test workflow. Preserve the intended
table, file paths, expressions, and already-correct references.

> [!CAUTION]
> If a Test pipeline still refers to DEV, do not run it. It could read or
> write the wrong environment. Do not change correctly remapped references
> just because another activity needs repair.

### Prepare Test data only when approved

1. In your Test Lakehouse, inspect **Files** and **Tables** before making
   changes. If source files and schemas already exist, investigate their
   contents instead of uploading or creating them again.
2. For a confirmed new, empty Lakehouse, follow the source-folder and CSV
   upload steps in [Lab 1](labs/Lab-01-Fabric-Foundation.md), using the
   **TST** Lakehouse. Create the required schemas only if absent. Lab 3B
   describes the separately used feedback file.
3. Before running the Test Bronze setup notebook or ingestion, check its
   default Lakehouse, pipeline connections, load modes, existing tables,
   expected overwrite effects, and authorized execution identity. Follow
   [Lab 2](labs/Lab-02-Bronze-Ingestion.md) only after those checks pass.
   Do not run a full load against data that must be preserved.
   Run the setup notebook once before `pl_espc26_ingest_retail`: the
   pipeline reads the configuration and audit tables that the notebook
   creates. The incremental parent pipeline also needs the Lab 2.1
   configuration table and files, and its AI activity needs the Lab 3B
   feedback file; do not run it until those are prepared in Test.
4. Continue through Silver, Gold, Warehouse, and AI checks only after the
   earlier stage succeeds and its output is validated. The Test process has
   not yet been rehearsed end to end in a clean attendee workspace.

## 7. Validate the deployed solution

Perform Test data preparation and execution only as part of your approved
workflow, after section 6 passes and the expected effects, identity, and
capacity costs have been reviewed. Do not copy data, configure credentials,
run a pipeline, or change a target merely because deployment succeeded.

1. If approved, prepare Test source data and configuration using Labs 1
   and 2, adapted to the Test workspace. Inspect existing data first. The
   Bronze setup is for a new Lakehouse; an eligible full load can replace
   Bronze data and schema, and incremental replay can duplicate rows.
2. After approved ingestion, transformation, and Gold processing, use the
   read-only trace and reconciliation checks in
   [Lab 6](labs/Lab-06-End-to-End-Validation.md). Record the actual run IDs,
   row counts, failures, and results.
3. Check that the Test Lakehouse SQL endpoint is synchronized. If an
   approved Test Warehouse materialization is required, review
   [warehouse_materialise.sql](sql/warehouse_materialise.sql) first: it
   creates tables and is intended for a first run, not an automatic refresh.
   Inspect the Warehouse schema and tables first. If they already exist,
   do not rerun this first-run script; review and approve a suitable refresh
   procedure separately. Confirm all references point to Test before
   executing. Run
   [benchmark.sql](sql/benchmark.sql) and compare like-for-like data.
4. Test the Test Data Agent only after its intended source and permissions
   are verified. Compare answers against the Test SQL results. Test the
   separate Foundry integration only if separately configured and approved.
5. Record deployment success separately from data, connection, reconciliation,
   and AI checks. Mark unavailable checks **blocked** or **not run**.

## 8. Limits of the portal route

The portal steps version DEV and promote definitions to Test. They do not
give you a complete, repeatable release. Plan for these limits:

* Deployment is manual. A commit does not deploy, and a deployment does not
  run any test.
* Deployment copies definitions, not data. Lakehouse files and tables are
  not copied. In the workshop deployment the Test Warehouse received Gold
  table definitions; check their data before relying on it.
* Not every reference is rebound. In the workshop deployment, notebook
  default Lakehouses and the pipeline references to notebooks and the child
  pipeline pointed to Test. Six Data Factory activity sources kept DEV IDs.
* Deployment rules do not cover every case. A notebook has a default
  Lakehouse rule. Do not assume a rule exists for a Data Factory connection;
  check the [supported rules](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/create-rules).
* Portal corrections are made by hand, one activity at a time, and leave no
  script to review or rerun. A later deployment overwrites paired pipeline
  definitions, so repeat the reference check after every deployment.
* Microsoft lists further
  [pipeline CI/CD limitations](https://learn.microsoft.com/en-us/fabric/data-factory/cicd-pipelines#known-limitations).
  For example, Teams and Outlook activities need a manual sign-in in each
  activity after deployment, and a promoted pipeline that invokes a dataflow
  keeps referencing the dataflow in the previous workspace.
* The Foundry agent is not a Fabric workspace item, so this pipeline does not
  deploy it.
* The portal needs a working interactive browser session. In the workshop
  environment one browser session stayed on the loading screen and then
  showed an `AppMetadataInaccessible` error. The cause was not established.
  Reload the page or sign in again; if it persists, use section 9.

## 9. Alternative: Fabric CLI and REST API

The Fabric CLI (`fab`) calls the same Fabric and OneLake APIs as the portal.
Use it when the portal is unavailable, or when you want steps you can review
and repeat. It changes Test exactly as the portal does, so the approvals and
checks in sections 6 and 7 still apply.

| Task                        | Portal                         | Fabric CLI and REST API                    |
|-----------------------------|--------------------------------|--------------------------------------------|
| Connect Git and commit      | Sections 2 and 3               | Not covered in this guide                  |
| Deploy DEV to TST           | Section 5                      | Deploy Stage Content API, no commands here |
| Upload source files         | Lab 1 upload steps             | `fab mkdir` and `fab cp`                   |
| Find DEV references         | Open every activity            | Search the definitions for IDs             |
| Correct references          | Reselect the Lakehouse by hand | `updateDefinition` with swapped IDs        |
| Run notebooks and pipelines | Run from the item              | `fab start` and `fab run`, not tested here |

In the workshop environment this route uploaded the 12 source files and
corrected six references in three Test pipelines. Each updated definition
matched its backup except for the swapped IDs. The commands below use
PowerShell. Run them from the `ESPC_Code_Lab` folder.

### Install and sign in

```powershell
pip install ms-fabric-cli
fab auth login
fab auth status
```

Choose the interactive browser sign-in and use your own Fabric account.
Confirm the account and tenant in the status output. Changes are recorded
under that account: a pipeline you update shows it as the last modifier, and
notebook activities can run under that identity.

### Inspect Test

These commands only read. Replace `<suffix>` with your own.

```powershell
$tstName = 'ESPC26_Retail_AI_TST_<suffix>'
$devName = 'ESPC26_Retail_AI_DEV_<suffix>'
$tstLh = "$tstName.Workspace/lh_espc26_retail.Lakehouse"

fab ls "$tstName.Workspace"
fab ls "$tstLh/Files"
fab ls "$tstLh/Tables"
```

Stop if the workspace holds unexpected items, or the Lakehouse already holds
files or tables you did not expect.

### Upload the source files

Use this only for a confirmed empty Test Lakehouse. It creates
`Files/source/retail` and uploads the eleven operational CSV files and
`ingestion_config.csv`, the same files as [Lab 1](labs/Lab-01-Fabric-Foundation.md).

```powershell
fab mkdir "$tstLh/Files/source"
fab mkdir "$tstLh/Files/source/retail"

$names = 'orders', 'order_items', 'products', 'customers', 'stores',
         'inventory', 'returns', 'return_items', 'refunds',
         'inventory_adjustments', 'campaigns', 'ingestion_config'
foreach ($n in $names) {
    $local = (Resolve-Path ".\data\$n.csv").Path
    fab cp $local "$tstLh/Files/source/retail/$n.csv"
}
fab ls "$tstLh/Files/source/retail"
```

Confirm that the listing shows all 12 files. To check content, copy a file
back and compare hashes. The result must be `True`.

```powershell
fab cp "$tstLh/Files/source/retail/orders.csv" "$env:TEMP\orders_check.csv" -f
(Get-FileHash .\data\orders.csv).Hash -eq (Get-FileHash "$env:TEMP\orders_check.csv").Hash
```

### Find DEV references in Test pipelines

This reads each Test pipeline definition and counts the DEV workspace and
DEV Lakehouse IDs in it. It changes nothing.

```powershell
$tstWsId = fab get "$tstName.Workspace" -q id
$tstLhId = fab get "$tstLh" -q id
$devWsId = fab get "$devName.Workspace" -q id
$devLhId = fab get "$devName.Workspace/lh_espc26_retail.Lakehouse" -q id

function Get-PipelineContent($wsId, $itemId) {
    $r = (fab api "workspaces/$wsId/items/$itemId/getDefinition" -X post `
        --show_headers --output_format json | ConvertFrom-Json).result.data[0]
    if ($r.status_code -eq 202) {
        $op = $r.headers.'x-ms-operation-id'
        do {
            Start-Sleep -Seconds 3
            $state = (fab api "operations/$op" --output_format json |
                ConvertFrom-Json).result.data[0].text.status
        } while ($state -notin 'Succeeded', 'Failed')
        $r = (fab api "operations/$op/result" --output_format json |
            ConvertFrom-Json).result.data[0]
    }
    $part = $r.text.definition.parts | Where-Object path -eq 'pipeline-content.json'
    [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($part.payload))
}

$pipelines = (fab api "workspaces/$tstWsId/items" -P type=DataPipeline `
    --output_format json | ConvertFrom-Json).result.data[0].text.value
foreach ($p in $pipelines) {
    $text = Get-PipelineContent $tstWsId $p.id
    $hits = ([regex]::Matches($text, "$devWsId|$devLhId")).Count
    '{0}: {1} DEV references' -f $p.displayName, $hits
}
```

A count above zero means the pipeline still reads or writes DEV. Do not run
it. The workshop deployment showed 2 for the parent pipeline, 6 for the
child, and 4 for the initial pipeline: one workspace ID and one Lakehouse ID
for each of the six activities in section 6.

### Correct the references

Do this one pipeline at a time, only for a pipeline with a count above zero.
Open the backup file and read the text around each DEV ID first. The swap is
right only when every DEV ID in the pipeline should become the matching Test
ID.

```powershell
$p = $pipelines | Where-Object displayName -eq 'pl_espc26_ingest_retail'
$original = Get-PipelineContent $tstWsId $p.id
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText("$PWD\$($p.displayName).backup.json", $original, $utf8)

$fixed = $original.Replace($devWsId, $tstWsId).Replace($devLhId, $tstLhId)
$part = @{
    path        = 'pipeline-content.json'
    payloadType = 'InlineBase64'
    payload     = [Convert]::ToBase64String($utf8.GetBytes($fixed))
}
$body = @{ definition = @{ parts = @($part) } } | ConvertTo-Json -Depth 6 -Compress
[IO.File]::WriteAllText("$PWD\update-body.json", $body, $utf8)

fab api "workspaces/$tstWsId/items/$($p.id)/updateDefinition" -X post -i "$PWD\update-body.json"
```

Then check the result:

1. Run the search again. The pipeline must show 0 DEV references.
2. Read the definition again and compare it with the backup. Only the IDs
   may differ; paths, queries, and expressions must be unchanged.
3. Keep the backup file. To restore the original, send it back with the same
   `updateDefinition` call.

`updateDefinition` replaces the whole pipeline definition in Test. It does
not change DEV, and the next deployment from DEV overwrites it again, so
repeat the search after every deployment. Do not store the backup or body
files in the Git repository.

### Options for automated CI/CD

The workshop does not configure or test these. They are the routes to
consider when you need a release that runs without manual steps:

* The [deployment pipelines REST API](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/pipeline-automation-fabric)
  can deploy a stage from Azure DevOps or GitHub Actions.
* A [variable library](https://learn.microsoft.com/en-us/fabric/cicd/variable-library/variable-library-overview)
  holds one value set per stage, for example the Lakehouse a Copy activity
  reads. Pipelines and notebooks read the active value, which removes
  hard-coded IDs from the definitions.
* The [fabric-cicd](https://microsoft.github.io/fabric-cicd/latest/) Python
  library deploys a Git repository folder to a workspace and replaces
  environment-specific values through a parameter file.
* The Azure DevOps Pipelines extension for Fabric runs Fabric CLI commands
  inside pipeline jobs.

Microsoft compares these approaches in
[CI/CD workflow options in Fabric](https://learn.microsoft.com/en-us/fabric/cicd/manage-deployment).

## Troubleshooting

* **Git connection blocked:** Check workspace Admin role, repository
  permissions, tenant settings, account, geography, and the exact portal
  error. Do not change a broad policy without approval.
* **Workspace unavailable for assignment:** Check capacity, permissions,
  and whether it is already assigned to another deployment pipeline.
* **Item missing or deployment failed:** Inspect deployment history,
  supported item types, dependencies, and permissions. Do not assume all
  items were deployed.
* **Test item points somewhere unexpected:** Stop execution, inspect the
  actual binding and connection, and choose an approved item-specific fix.
  Do not assume that a same-named resource is the Test resource.
* **No data or inconsistent results:** Confirm approved data preparation,
  endpoint synchronization, and Warehouse refresh before comparing results.

## Microsoft references

* [Get started with Git integration](https://learn.microsoft.com/en-us/fabric/cicd/git-integration/git-get-started)
* [Get started with deployment pipelines](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/get-started-with-deployment-pipelines)
* [Notebook deployment and Lakehouse binding](https://learn.microsoft.com/en-us/fabric/data-engineering/notebook-source-control-deployment)
* [Lakehouse Git and deployment behavior](https://learn.microsoft.com/en-us/fabric/data-engineering/lakehouse-git-deployment-pipelines)
* [Deployment process and automatic binding](https://learn.microsoft.com/en-us/fabric/cicd/deployment-pipelines/understand-the-deployment-process)
* [Fabric CLI](https://microsoft.github.io/fabric-cli/)
* [Update Item Definition REST API](https://learn.microsoft.com/en-us/rest/api/fabric/core/items/update-item-definition)
