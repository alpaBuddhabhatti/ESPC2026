---
title: Lab 5 - Investigate Why Sales Declined with Fabric Data Agent and Foundry
description: Use trusted Warehouse sales evidence and enriched customer feedback to investigate an Electronics sales decline
author: Alpa Buddhabhatti
ms.date: 2026-12-01
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Data Agent
  - customer feedback
  - Microsoft Foundry
estimated_reading_time: 15
---

# Lab 5 — Why Are Sales Down? Data Agent + Customer Feedback + Foundry

## Objective

Answer one business question: **Why did Electronics sales decline from September 2025 to September 2026?**

Use one Fabric Data Agent, `da_espc26_retail_insights`, to investigate sales, inventory, returns and refunds in the Warehouse. If you completed the optional [Lab 3B feedback enrichment](Lab-03B-AI-Functions.md), use the customer feedback as **additional context** for the same investigation. Then connect the published Data Agent to a Foundry agent.

**Do not create a second feedback agent for this core lab.** Feedback is an optional additional data source for the *same* Data Agent, not a separate refund or sentiment scenario.

```text
Main question: Why are Electronics sales down?
                        |
            Fabric Data Agent
                        |
        wh_espc26_retail (Gold)
           |                  |
    Sales / inventory    Optional customer_feedback
    returns / refunds    (AI-enriched, pending review)
           |                  |
           +--------+---------+
                    |
       Data Agent evidence and limitations
                    |
        Foundry agent: explanation + actions
```

## Before starting

1. Complete [Lab 4](Lab-04-Gold-Analytics.md). Confirm `wh_espc26_retail` contains the operational Gold tables and that [benchmark.sql](../sql/benchmark.sql) runs.
2. **Optional feedback:** Complete [Lab 3B](Lab-03B-AI-Functions.md), validate eight enriched feedback rows, and follow Lab 4 to publish `gold.customer_feedback` using [warehouse_feedback.sql](../sql/warehouse_feedback.sql). If this step was not completed successfully, skip feedback questions.
3. You need permission to create a Fabric Data Agent. Foundry access and the Fabric IQ Data Agent connection are optional if unavailable.

## Part A — Create the Fabric Data Agent

1. In your DEV Fabric workspace, select **New item → Data agent**.
2. Name it `da_espc26_retail_insights`.
3. Add `wh_espc26_retail` as a data source from **your own workspace**.
4. From schema `gold`, select the operational tables needed for the investigation:

   - `fact_sales`, `sales_variance` and `dim_product` — sales movement by category and product
   - `dim_store` — stores
   - `inventory_health` — possible stock constraints
   - `fact_returns`, `return_performance` and `fact_refunds` — returns and refund context

5. **Optional customer feedback:** If `gold.customer_feedback` exists and your data owner permits unreviewed AI-generated fields to be queried, also select `gold.customer_feedback`. Its `sentiment` and `summary` are AI-generated with `review_status = 'pending'`; they are not approved evidence or proof of the cause. Keep the original `feedback_text` available when interpreting them.
6. In **Setup → Agent instructions**, paste:

   ```text
   You help investigate the question: Why did Electronics sales decline?

   Query only the selected tables in wh_espc26_retail.gold.
   Compare September 2025 and September 2026 explicitly.
   Sales means SUM(fact_sales.net_revenue), in GBP, before refunds.
   Calculate percentage change as 100 * (current - prior) / prior;
   handle a zero prior period safely.
   Investigate products, stores, inventory, returns and refunds.
   Do not double count refunds or interpret correlation as causation.

   If customer_feedback is available, consider feedback_text alongside
   sentiment and summary, and label all AI-generated interpretations
   with review_status = pending as unreviewed customer context.
   Do not claim feedback proves the reason for the overall decline.

   Use returned data, never invented numbers or invented causes.
   Separate observed facts, possible explanations, missing evidence,
   and actions requiring human review.
   ```

7. Save the Data Agent.

## Part B — Test the sales decline and feedback questions

Ask these questions **in order**:

1. **What happened?** “How did Electronics net revenue change between September 2025 and September 2026? Give both totals and the percentage change.”
2. **Where?** “Which products and stores contributed most to the Electronics decline?”
3. **What other evidence exists?** “Do inventory levels, returns or refunds suggest issues we should investigate? Separate facts from possible explanations.”
4. **What are customers saying?** *(Only if feedback is available and authorized)* “Summarize customer feedback associated with the relevant products. Quote or paraphrase the source feedback text, identify themes, and clearly label AI sentiment and summaries as unreviewed.”
5. **Decision:** “Based on all available evidence, what are three actions a retail manager should investigate next? State what we still cannot prove.”

**Verify the first answer against [benchmark.sql](../sql/benchmark.sql).** For the original fixture, September Electronics net revenue is **£981,000 in 2025** and **£585,000 in 2026**: a decline of approximately **40.4%**. Do not hard-code these values in agent instructions; they may change after incremental loads.

For optional feedback, check the eight source rows and the `pending` review status against [Lab 3B](Lab-03B-AI-Functions.md). If feedback is missing, the agent should say it is unavailable—not invent customer opinions.

## Part C — Connect the Data Agent to Foundry (optional)

1. Publish the tested Fabric Data Agent.
2. Open an approved Microsoft Foundry project and create a text agent named `retail-insights-agent` using an available model deployment.
3. Under **Tools → Add**, select **Fabric IQ (OneLake Catalog)** if available, filter by **Data agent**, and connect the published `da_espc26_retail_insights`.
4. In Foundry agent instructions, say:

   ```text
   Your goal is to help a retail manager investigate why Electronics
   sales declined between September 2025 and September 2026.
   Use the connected Fabric Data Agent for Warehouse evidence.
   Include customer feedback only if the Data Agent has approved access.
   Report verified numbers, customer themes, possible explanations,
   missing evidence, and three practical next steps.
   Never claim to know the cause without supporting evidence.
   ```

5. Ask:

   ```text
   Why are Electronics sales down? Compare September 2025 and 2026,
   investigate products, stores, inventory, returns, refunds and
   any available customer feedback. What is supported by data,
   what remains uncertain, and what should we do next?
   ```

6. Confirm the Foundry agent calls the connected Fabric Data Agent and check its numbers against the same Warehouse benchmark.

The Fabric IQ connection may be a preview capability and may not be enabled for every attendee. Check your environment's permissions and availability. If unavailable, finish Part B; do not report Foundry execution as complete.

## Expected result

A business-ready investigation that shows **the revenue decline**, identifies **where the change occurred**, incorporates **customer feedback where available**, and separates **evidence from hypotheses** before proposing actions.

**Finish:** Continue to [Lab 6](Lab-06-End-to-End-Validation.md).

> **Important:** This is the intended workshop flow. The Warehouse SQL and feedback integration have not been end-to-end executed in every attendee environment. Verify the tables, permissions, model response and numerical results in your own workspace.
