---
title: Lab 5 - Add Data Agent and Foundry
description: Build a grounded AI experience over trusted Gold analytics data
author: Alpa Buddhabhatti
ms.date: 2026-11-22
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Data Agent
  - Microsoft Foundry
  - AI
estimated_reading_time: 12
---

## Objective

Use Fabric Data Agent and Microsoft Foundry for multiple questions on governed Gold data. Sales decline is one example; stock replenishment and refunds are independent cases.

## Input

* Validated Gold tables
* Warehouse SQL endpoint
* Optional Fabric Data Agent and Foundry access

## Lab 5A — Part 1: Create the Fabric Data Agent

1. In your DEV workspace, select **New item**, then **Data agent**. Name it
   `da_espc26_retail_insights`.
2. Select **Add a data source**, choose `wh_espc26_retail` from your own DEV
   workspace, and select **Add**. In the schema browser, select the ten
   operational tables in `gold`. Leave `customer_feedback` unselected.
3. In **Setup**, open **Agent instructions**. Paste the following instructions, adapted from the 30 November DEV Data Agent definition:

   ```text
   Use only selected operational Gold tables in wh_espc26_retail. Answer from query results; never invent values, sources, dates or reasons. State the period, metric and limitations. Use GBP. Net revenue is SUM(gold.fact_sales.net_revenue), before refunds. Net sales subtracts completed refunds once. Compare September 2025 and September 2026 explicitly; filter Electronics when requested. Percentage change is (current minus prior) / prior, guarding zero denominators. sales_variance is specific to these periods. Inventory snapshots do not prove causation. Avoid double counting facts. Pending refund exposure is the sum of pending amounts. Separate observations from hypotheses; ask for missing evidence. Warehouse Gold can be stale until refreshed from Silver. Recommendations require human review.
   ```
4. Define how the agent calculates:
   * Net revenue
   * Sales variance
   * Return rate
   * Refund exposure
   * Inventory risk
5. Define the current and previous periods for each question. The
   `sales_variance` table compares September 2025 with September 2026; it is
   not a generic latest-period comparison.
6. Save the instructions and test responses against SQL. Warehouse Gold must be refreshed after Silver changes.

`gold.customer_feedback` contains automatically published, unreviewed AI
outputs. Do not include it in the agent unless the data owner explicitly
permits that use. If included, instruct the agent to label the sentiment and
summaries as unreviewed AI interpretations and not as proof of causation.

## Lab 5A — Part 2: Test the Data Agent

Ask:

1. How did Electronics net revenue (before refunds) change from September 2025 to September 2026? What evidence may explain the change?
2. Which selling products contributed most to the decline?
3. Which regions and stores require attention?
4. Are inventory shortages associated with reduced sales?
5. Which categories have the highest return rate?
6. Which refunds have exceeded seven days?
7. What is the total pending refund exposure?

Compare every numerical result, currency, and period with the Warehouse SQL
result. Treat generated explanations as hypotheses unless the data supports
them.

## Lab 5B — Part 3: Configure the Foundry agent

1. Publish the tested Fabric Data Agent from its **More items** menu. Keep
   Microsoft Copilot publishing off unless explicitly required.
2. Open your approved Foundry project with access to the DEV data. Create a
   text agent named `retail-insights-agent` and select an existing approved
   model deployment.
3. In the agent playground, open **Setup**. Under **Tools**, select **Add**,
   **Add tools**, then **Fabric IQ (OneLake Catalog)**. Filter by **Data agent**,
   select your published DEV Data Agent, and select **Add**. Remove the default
   web search tool if it is not required.
4. Add instructions that require:
   * Evidence-based answers
   * Explicit time periods
   * Metric definitions
   * Separation of correlation and causation
   * Clear assumptions and limitations
5. Save the agent and test it with the same questions. Verify that the
   Data Agent tool was called and compare the answers with Warehouse SQL.

Fabric IQ is a preview feature. Check its terms, possible costs, and data
processing boundaries before use. The signed-in identity needs access to the
published Data Agent and its underlying data. Attendee access and connection
identity must be verified separately; a successful instructor test does not
establish access for others.

## Foundry task

Ask the agent to:

```text
Analyze why ESPC Retail Group sales declined. Use the governed
sales, returns, refunds, and inventory data. Identify the strongest
evidence, separate observations from assumptions, and recommend
three prioritized actions. Include the metrics and period used.
```

## AI flow

**Architecture reference:** Fabric Data Agent and Microsoft Foundry evidence flow (see workshop presentation).

## Validation

| Check | Expected result |
|---|---|
| Data scope | Gold data only |
| Time period | Stated in the answer |
| Numeric results | Match Warehouse SQL |
| Explanation | Distinguishes evidence and assumptions |
| Recommendations | Linked to observed results |
| Unsupported request | Handled without inventing data |

## Result

The solution converts validated analytics into an explainable AI-assisted investigation.

## Fallback

If Data Agent or Foundry is unavailable, use the instructor's verified agent demonstration while continuing with the same benchmark questions.


## Timebox and access
35 minutes for Data Agent and 40 minutes for Foundry, including practice. Verify the supported connection and identity in advance; if unavailable use instructor evidence. Record the actual SQL benchmark before assessing agent answers.


## Implementation resources and boundaries
Use September 2025 versus September 2026 explicitly; benchmark net revenue before refunds. Ask for missing evidence rather than causal certainty. The fixture has three selling products and three stores; product and store effects are confounded by design. Do not infer causation.

## Expected result and verification

**Expected result:** When available and configured, the Data Agent and Foundry
agent answer using approved Gold evidence, with stated periods and limitations.
The wording varies; generated explanations are not proof of causation.

1. Open `da_espc26_retail_insights` and inspect its selected data sources.
   Confirm that only authorized Gold objects are included. If unreviewed
   feedback is explicitly authorized, confirm it is identified as unreviewed
   AI-generated context, not approved evidence.
2. Run the September Electronics query in
   [benchmark.sql](../sql/benchmark.sql) against the current Warehouse data
   and record the actual totals. Ask the Data Agent for the same periods and
   net-revenue measure. Compare each number and period with SQL, then check
   that the answer distinguishes observation from assumption.
3. If the supported connection is available, ask `retail-insights-agent` the
   same question and inspect its cited evidence and limitations. Compare its
   numbers with the same SQL results. Test an unsupported question and confirm
   that the response does not invent evidence.
4. Record each service's configuration, answer, comparison, and actual status
   separately. Mark unavailable access, connection, or execution **blocked**
   or **not run**; an instructor demonstration does not validate your own
   agent or connection.


Next: [Lab 6 — End-to-end validation](Lab-06-End-to-End-Validation.md). If either AI capability is unavailable, record it as blocked and continue with SQL validation.
