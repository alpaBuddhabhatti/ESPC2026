---
Title: Lab 0 - Verify the ESPC Workshop Environment

Description: Confirm access and capabilities required for the ESPC 2026 workshop

Author: Alpa Buddhabhatti

ms.date: 2026-11-27
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - workshop
  - prerequisites
estimated_reading_time: 5
---

## Objective

Confirm access, select a unique attendee suffix, and create your
attendee-owned DEV Fabric workspace before building the solution. TST and PRD
are managed through the approved CI/CD process, not through direct lab work.

## Input

* Your own Fabric-enabled account and access to a suitable Fabric capacity
* Browser
* [Workshop data folder](../data/) (the [optional audit workbook](../Optional_Resources/WORKSHOP_EXECUTION_AUDIT.xlsx) is not required)

## Start here

Download the complete repository ZIP from [GitHub](https://github.com/alpaBuddhabhatti/ESPC2026), extract it once, and open `ESPC_Code_Lab`. Keep pipeline template ZIPs intact. Only DEV is needed now; TEST is a later exercise and PROD is not used.

## Get the workshop files

1. Open the [data folder](../data/) in the workshop materials. The **11 operational CSV files** and **`ingestion_config.csv`** are the initial Lab 1 inputs. `manifest.json` contains expected row counts and is for reference only: **do not upload it to the Lakehouse**. Lab 3B's `customer_feedback.csv` is stored separately in [`data/lab_03b`](../data/lab_03b/).
2. If you downloaded the whole repository ZIP, extract it once and open `ESPC_Code_Lab/data`.
3. Optional: use the [execution audit workbook](../Optional_Resources/WORKSHOP_EXECUTION_AUDIT.xlsx) for instructor-led testing; attendees do not need it to complete Lab 0 or the core route.

Keep the data files on your computer. You will upload them to your own
Lakehouse in Lab 1. The setup notebook and pipeline template are separate
Lab 2 resources.

## Choose your unique suffix

Use a short attendee-specific suffix to avoid workspace collisions:

* Initials and number: `ab01`
* Conference seat or attendee number: `s042`
* Team identifier: `team03`

Use these ESPC-prefixed environment names:

```text
ESPC26_Retail_AI_DEV_ab01
ESPC26_Retail_AI_TST_ab01
ESPC26_Retail_AI_PRD_ab01
```

Replace `ab01` with your own suffix. Use lowercase letters and numbers in the
suffix, and use the same suffix for all three new workspaces. Record it in the
audit workbook. Create and use only your own DEV workspace for the lab. TST
and PRD are targets for the approved CI/CD process.

## Steps

1. Open <https://app.powerbi.com/>.
2. Sign in with your own Fabric account.
3. Select **Workspaces** from the left navigation.
4. Select **New workspace**.
5. Enter the new development workspace name using your suffix, for example
   `ESPC26_Retail_AI_DEV_<suffix>`.
6. Enter this description:

   `ESPC 2026 retail AI workshop development environment`

7. Expand **Advanced**.
8. Select a Fabric-capable capacity that you or your organization can use.
   The workshop does not provide capacity. If it is unavailable, contact
   your organization's Fabric or capacity administrator before continuing.
9. Select **Apply**.
10. Confirm that the workspace opens successfully.
11. In the DEV workspace, open **New item** or **Create** and confirm that the
    following item types are visible:

    * Lakehouse
    * Warehouse
    * Data Pipeline
    * Notebook
    * Data Agent, if available
12. In the development workspace, open **Manage access** and confirm your
    account has a role that permits creating and editing items, such as
    Contributor, Member, or Admin.
13. Open the downloaded source package.
14. Confirm that it contains all expected files and the `data` folder.
15. Record unavailable optional capabilities without stopping the core workshop.
16. Note the DEV workspace name and capacity name so you can select the right workspace in subsequent labs.

The suffix in the example is not part of a fixed workspace name. For example,
if your suffix is `s042`, your development workspace is
`ESPC26_Retail_AI_DEV_s042`. Use that same suffix in all three names.

## Capacity checks

Before continuing, verify:

* The Fabric capacity is running
* You can create a Lakehouse
* You can create a Warehouse
* The capacity is not paused and any trial remains valid throughout the session
* You can contact your organization's capacity or workspace administrator if blocked

Do not create items until your new development workspace opens successfully.
Attendees must arrange their own capacity access; capacity is not supplied by
the workshop. Confirm any applicable charges with your organization. Use your
own new workspaces and create your own Fabric items.

## Source inventory

The package must include:

* `orders.csv`
* `order_items.csv`
* `products.csv`
* `customers.csv`
* `stores.csv`
* `inventory.csv`
* `returns.csv`
* `return_items.csv`
* `refunds.csv`
* `inventory_adjustments.csv`
* `campaigns.csv`
* `ingestion_config.csv`

## Validation

| Check | Expected result |
|---|---|
| Fabric sign-in | Successful |
| Capacity | Available |
| Workspace permission | Create permission available |
| Development workspace | Opens and uses the selected suffix |
| TST and PRD | Reserved for the approved CI/CD process; no direct lab changes |
| Capacity assignment | Fabric-capable capacity assigned |
| Pipeline and Notebook | Available |
| Source package | All files visible |
| Data Agent | Available or fallback selected |
| Microsoft Foundry | Available or fallback selected |

## Result

You are ready to create the ESPC workshop solution. Next: [Lab 1 — Fabric foundation](Lab-01-Fabric-Foundation.md).

## Audit checkpoint

Add a row to the `Lab Steps` worksheet for creating the DEV workspace. Record
TST and PRD as not run until the approved CI/CD process handles them.

Record:

* Workspace name
* Capacity name
* Actual result
* Status: `succeeded`, `failed`, or `blocked`
* Screenshot path or description
* Any error shown by Fabric

Do not mark the DEV workspace as succeeded until it is visible in the workspace
list and opens successfully.

## Fallback

If you cannot assign an accessible Fabric capacity or create the required
items, record the lab as blocked and contact your organization's administrator.
Do not substitute the instructor's workspace. Data Agent and Foundry can be
demonstrated by the instructor without blocking the core data labs.

## Expected result and verification

**Expected result:** Your own DEV workspace is accessible on a suitable
capacity, and you have the workshop source files. TST and PRD are
not created or operated directly in this lab.

1. Select **Workspaces**, open `ESPC26_Retail_AI_DEV_<suffix>`, and confirm
   the name and your create/edit access.
2. Check that the selected capacity is available and that **New item** offers
   the core item types listed in the steps above.
3. Open the local `data` folder. Confirm the required 11 operational CSVs and `ingestion_config.csv` are present. Note your workspace and capacity names; use the optional workbook only if you wish.
4. Record any unavailable core requirement as **blocked**. Record optional
   Data Agent or Foundry access separately; do not mark it as passed without
   checking it.
