---
title: Lab 6 - Investigate Why Sales Are Down Using Foundry and Fabric IQ
description: Connect a published Fabric Data Agent to Microsoft Foundry through Fabric IQ and investigate the Electronics sales decline
author: Alpa Buddhabhatti
ms.date: 2026-12-01
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Fabric Data Agent
  - Microsoft Foundry
  - Fabric IQ
estimated_reading_time: 12
---

# Lab 6 — Investigate Why Sales Are Down with Foundry + Fabric IQ

## Objective

Use **Microsoft Foundry** to investigate the business question:

> **Why did Electronics sales decline between September 2025 and September 2026, and what should we do next?**

Foundry uses **Fabric IQ (OneLake Catalog)** to call the **published Fabric Data Agent** from [Lab 5](Lab-05-AI-Experience.md). The Data Agent retrieves governed evidence from **Warehouse Gold**, including customer feedback if it was added and authorized in Lab 5.

```text
Retail manager asks: Why are Electronics sales down?
                       |
                       v
                 Foundry agent
                       |
                       v
          Fabric IQ (OneLake Catalog)
                       |
                       v
         Published Fabric Data Agent
                       |
                       v
    wh_espc26_retail.gold
    Sales | Products | Stores | Inventory
    Returns | Refunds | Optional Customer Feedback
                       |
                       v
    Findings + Uncertainties + Recommended Actions
```

## Prerequisites

1. Complete [Lab 4](Lab-04-Gold-Analytics.md) and run [benchmark.sql](../sql/benchmark.sql) in `wh_espc26_retail`.
2. Complete [Lab 5](Lab-05-AI-Experience.md). Test and **publish** `da_espc26_retail_insights` in your Fabric DEV workspace.
3. Have an approved **Microsoft Foundry project**, an available model deployment, and permission to access the published Fabric Data Agent. Your environment must support the **Fabric IQ (OneLake Catalog)** tool.
4. **Optional:** If you completed [Lab 3B](Lab-03B-AI-Functions.md) and published `gold.customer_feedback` in Lab 4, confirm the Fabric Data Agent has been explicitly authorized to use it. If not, continue with operational evidence only.

## Step 1 — Connect the Fabric Data Agent in Foundry

1. Open your **Microsoft Foundry** project.
2. Create or open a text agent named `retail-insights-agent`; select an available approved model deployment.
3. In the agent playground, open **Setup → Tools → Add**.
4. Select **Fabric IQ (OneLake Catalog)**, filter by **Data agent**, and select your published `da_espc26_retail_insights` from Fabric.
5. Save the connection. Confirm you have access to the agent and its underlying Warehouse data. Do not select an unrelated Data Agent.

**Note:** Fabric IQ availability and menu labels can depend on the Foundry experience and preview eligibility. If this tool is missing, record the connection as unavailable; do not claim the integration succeeded.

## Step 2 — Set the Foundry agent instructions

Paste into the Foundry agent instructions:

```text
You assist a retail manager investigating declining Electronics sales.
Use the connected Fabric Data Agent through Fabric IQ for all business data.
Compare September 2025 with September 2026 using net revenue before refunds,
in GBP. Find the products or stores most affected and examine any relevant
inventory, returns, refunds, campaign evidence if connected, and authorized customer feedback.
Treat AI-generated feedback sentiment and summaries as unreviewed.
Separate verified findings from possible explanations.
Never invent evidence or assert a cause that the data cannot prove.
Present three decision options with evidence, expected benefit, risks and missing information.
Require HUMAN APPROVAL before any action. Never claim to execute changes.
```

Save the agent.

## Step 3 — Ask the business question

In the **Foundry agent playground**, submit this prompt:

```text
Why are Electronics sales down?

Compare September 2025 and September 2026 net revenue.
Show the percentage change and the products and stores most affected.
Check whether inventory, returns, refunds, promotions and available customer feedback
provide relevant evidence. Explain what the data shows versus what is
only a possible reason. Recommend three actions for the retail manager.
```

## Three decision options — manager review

Following the Ignite decision-brief pattern, ask Foundry to compare these **candidate options**, not to execute them:

| Option | Evidence to check | Proposed action |
|---|---|---|
| 1 — Inventory availability | Low-stock product/store combinations and sales decline | Investigate replenishment and availability history |
| 2 — Promotion effectiveness | Campaign dates and affected products | Review campaign execution, visibility and conversion with the marketing team |
| 3 — Customer experience | Returns, refunds and authorized feedback | Investigate delivery, product quality and refund delays |

For each option, ask for supporting source tables, expected benefit, risks, missing evidence and a proposed owner. Rank only where evidence supports a ranking. If promotion data is unavailable, label that option unverified. Do not invent uplift estimates. **HUMAN APPROVAL REQUIRED.**

These options adapt the Ignite investigation pattern to the ESPC dataset; they are illustrative, not a transcript of the Ignite live response.

## Step 4 — Validate the result

Check the Foundry response and its tool-call or run details:

| Check | Expected outcome |
|---|---|
| Connection | Foundry invokes the published Fabric Data Agent via Fabric IQ |
| Grounding | Evidence comes from `wh_espc26_retail` |
| Sales comparison | Uses September 2025 versus September 2026, in GBP |
| Source benchmark | Figures match [benchmark.sql](../sql/benchmark.sql) |
| Feedback (optional) | Only included if available and authorized; AI outputs marked unreviewed |
| Conclusion | Facts are separate from possible causes |
| Actions | Three practical steps supported by the evidence |

For the **original unchanged workshop data**, the benchmark is **£981,000 (September 2025)** versus **£585,000 (September 2026)**, approximately **40.4% lower**. If you have applied incremental changes, use the actual current Warehouse results instead.

If the Foundry response is inconsistent, test the same question directly in the Fabric Data Agent, compare it with the Warehouse SQL benchmark, and inspect whether Foundry called the correct Data Agent. A good-sounding answer without a successful tool call is **not** a passed integration test.

## Expected result

A Foundry-powered explanation of **what changed in Electronics sales**, **what the available business and customer evidence suggests**, **what remains unproven**, and **what a retail manager should investigate next**.

**Lab complete:** The Fabric IQ → Data Agent tool call is visible, the key sales figures reconcile with the Warehouse, and the answer separates evidence from hypotheses.

If the integration is unavailable, you may demonstrate the question directly in the Fabric Data Agent, but record the Foundry integration as **not run** rather than successful.

> **Scope:** This lab is about **Foundry + Fabric IQ + Fabric Data Agent and the sales-decline investigation**. Git version control, deployment pipelines, and separate order/refund lineage exercises are covered in [the CI/CD guide](../CICD-Fabric-Portal-Steps.md) and earlier labs, not here.
