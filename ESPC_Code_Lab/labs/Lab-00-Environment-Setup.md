---
Title: Lab 0 - Create your Fabric workspaces
Description: Create your own DEV, TST and PRD workspaces for the ESPC workshop
Author: Alpa Buddhabhatti
ms.topic: tutorial
---

## Objective

Create three Microsoft Fabric workspaces: DEV, TST and PRD. All other Fabric resources are created in later labs.

## Prerequisites

- A Fabric-enabled account with permission to create a workspace.
- Access to a Fabric-capable capacity.

## Steps

1. Open [Microsoft Fabric](https://app.fabric.microsoft.com/) and sign in.
2. Select **Workspaces** in the left navigation, then **New workspace**.
3. Enter the workspace name `ESPC26_Retail_AI_DEV_<suffix>`. Replace `<suffix>` with your own initials and a number, for example `ESPC26_Retail_AI_DEV_ab01`.
4. Under **Advanced**, select an available Fabric-capable capacity that you are authorised to use.
5. Select **Apply** to create the workspace.
6. Repeat steps 2–5 for the TST and PRD workspaces, using the same suffix and an approved Fabric capacity.

| Workspace name (example) | Purpose |
|---|---|
| `ESPC26_Retail_AI_DEV_ab01` | Development — complete the hands-on labs here |
| `ESPC26_Retail_AI_TST_ab01` | Testing — deployment target for Lab 6 |
| `ESPC26_Retail_AI_PRD_ab01` | Production — reserved for the deployment architecture; leave empty |

## Expected result

All three workspaces appear under **Workspaces** and open successfully with the selected Fabric capacity. Use only DEV for Lab 1 onward until the deployment exercise. Leave TST and PRD empty. If you cannot create it or assign capacity, contact your Fabric administrator.

**Stop here.** Do not create any Lakehouse, Warehouse, pipeline or notebook yet.

Next: [Lab 1 — Build the Fabric Foundation](Lab-01-Fabric-Foundation.md).
