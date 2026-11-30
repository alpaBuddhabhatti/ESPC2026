---
title: Lab 3B - Enrich Customer Feedback with Fabric AI Functions
description: Use Microsoft Fabric AI Functions to structure customer feedback for review
author: Alpa Buddhabhatti
ms.date: 2026-11-26
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - AI Functions
  - customer feedback
  - sentiment
estimated_reading_time: 12
---

## Optional exercise

Skip directly to [Lab 4](Lab-04-Gold-Analytics.md) if AI Functions are unavailable. Operational Gold does not depend on feedback enrichment.

## Objective

Use Fabric AI Functions to turn unstructured customer feedback into candidate
sentiment and summary fields. This helps investigate whether customer feedback
provides context for declining sales, inventory issues, or refund experiences.

## Duration

35 minutes.

## Use case

The retail scenario investigates a possible Electronics sales decline; Lab 4 validates the numerical evidence.
The unstructured feedback may provide additional context:

* Is the feedback positive, negative, or mixed?
* Does the customer mention delivery, damage, refunds, or product quality?
* Which evidence is directly stated by the customer?
* Which generated interpretation requires human review?

## Why Fabric AI Functions

**Architecture reference:** Fabric AI Functions feedback enrichment workflow (see workshop presentation).

Fabric AI Functions enrich data rows inside the Fabric development and
analytics workflow.

| Capability | Role in this lab |
|---|---|
| Copilot | Helps the developer write or review code |
| Fabric AI Functions | Enriches feedback rows with generated candidate fields |
| Fabric Data Agent | Answers governed business questions |
| Microsoft Foundry | Synthesizes evidence and proposed actions |

Do not describe these capabilities as interchangeable.

## Input

* [`data/lab_03b/customer_feedback.csv`](../data/lab_03b/customer_feedback.csv)
* `notebooks/nb_espc26_ai_enrichment.ipynb`
* A working `lh_espc26_retail`
* Access to Fabric AI Functions in your own capacity and tenant

The feedback file contains eight synthetic rows and is separate from the eleven
operational ingestion sources.

## Steps

1. Download [`customer_feedback.csv`](../data/lab_03b/customer_feedback.csv) from the dedicated Lab 3B data folder and upload **the CSV file** to `Files/source/retail/` in your own Lakehouse. The notebook reads that Lakehouse path; do not copy the `lab_03b` folder into the Lakehouse.
2. Import `notebooks/nb_espc26_ai_enrichment.ipynb`.
3. Attach the Notebook to `lh_espc26_retail`.
4. Verify that AI Functions are available in your Fabric capacity and runtime.
   The calls consume capacity. On Spark 4.1, the notebook applies
   [Microsoft's Runtime 2.0 workaround](https://learn.microsoft.com/fabric/data-science/ai-functions/runtime-2-0-workarounds#configure-pyspark-ai-functions).
5. Run the notebook cell. It loads Bronze, calls the sentiment and summary
   functions, and writes complete results to `silver.customer_feedback_enriched`.
6. Confirm eight unique feedback IDs and compare the original text with the
   source CSV. Inspect generated values against that text and record mistakes.
7. Confirm each result is marked `pending`. The feedback Gold notebook
   publishes complete feedback rows, but does not change their review status.
   The AI fields are unreviewed and must not be presented as verified facts.

Run one enrichment at a time, and run the feedback Gold notebook only after
the current enrichment notebook reports success. The DEV incremental pipeline
can orchestrate these notebooks in sequence when configured as described in
[Lab 02_1](Lab-02_1-Incremental-Retail.md); it is not scheduled by this lab.
The notebook records a run ID and status in
`silver.customer_feedback_run_status`; Gold checks this against the Silver
rows. A failure before the status write can leave an older success status, so
always check the latest notebook run as well. This teaching check is not a
transaction across tables.

## Required outputs

`silver.customer_feedback_enriched` must contain:

* `feedback_id`
* `product_id`
* `feedback_text`
* Generated `sentiment`
* Generated `summary`
* `review_status`
* `enrichment_run_id`

The original feedback text remains available in every result row.

## Human review exercise

Review these examples carefully:

| Feedback | Check |
|---|---|
| Laptop works well but delivery was late | Mixed evidence in one comment |
| Monitor arrived damaged | Clear negative evidence |
| Easy setup and helpful service | Clear positive evidence |
| Refund took too long | Refund experience, not necessarily product quality |

Record:

* Whether the generated sentiment is reasonable
* Whether the summary changes the meaning
* Which statements are customer evidence
* Which statements are generated interpretations
* Whether a human reviewer would approve or reject the generated values

## Validation

| Check | Expected result |
|---|---|
| Input rows | 8 |
| Unique feedback IDs | 8 |
| Enriched output rows | 8 |
| Original text | Preserved |
| Review status | `pending` |
| Generated values | Visible beside source text |
| Downstream use | Published to Gold in Lab 4 only after successful enrichment |

## Connection to the main story

This lab can add context, but it does not replace the structured evidence:

* Warehouse SQL proves the revenue decline
* Silver and Gold identify reliable sales, inventory, return, and refund records
* Fabric AI Functions produce candidate interpretations of customer feedback
* Lab 4 publishes complete feedback to Gold with its `pending` review status
* Human review is needed before treating generated interpretations as trusted
* Data Agent and Foundry access requires an explicit governance decision

## Business boundary

AI Functions output is not proof of causation. A generated summary may explain
customer sentiment, but it cannot independently prove why overall sales
declined.

## Fallback

If Fabric AI Functions are unavailable:

1. Continue from the preserved Bronze feedback
2. Manually label two rows
3. Explain that manual labels are not AI-generated results
4. Review an instructor-provided live output if available
5. Continue to Lab 4 using the operational Gold model

Do not report the fallback as successful AI Functions execution.

## Gold handoff

Run `nb_espc26_feedback_to_gold` in [Lab 4](Lab-04-Gold-Analytics.md) after
this lab succeeds. It publishes the original text and AI fields to
`gold.customer_feedback`, including `review_status`. An existing Gold table can
be stale if enrichment or the Gold refresh fails. Verify the current run before
using it.

## Expected result and verification

**Expected result:** If AI Functions run successfully, eight uniquely
identified feedback rows are preserved in Bronze and enriched in Silver with
candidate sentiment and summaries marked `pending` for human review.
Generated wording and classifications can vary.

1. Open the AI enrichment notebook output and check the run for errors. In a
   notebook attached to `lh_espc26_retail`, run:

   ```sql
   %%sql
   SELECT COUNT(*) AS rows_loaded, COUNT(DISTINCT feedback_id) AS unique_ids
   FROM bronze.customer_feedback;
   ```

   Both values should be **8**. Compare the Bronze text with
   [the source file](../data/lab_03b/customer_feedback.csv).
2. If enrichment succeeded, run this in another cell:

   ```sql
   %%sql
   SELECT feedback_id, product_id, feedback_text, sentiment, summary, review_status
   FROM silver.customer_feedback_enriched
   ORDER BY feedback_id;
   ```

   Confirm eight distinct IDs, original text matching Bronze, visible
   generated fields, and `pending` on every row. Compare each sentiment and
   summary with its original text; record errors or ambiguity rather than
   treating generated text as fact or automatically approved.
   Check `silver.customer_feedback_run_status` for a single `succeeded` row
   with the run ID printed by this successful notebook run.
3. Record Bronze loading and AI enrichment separately in the audit workbook.
   If the AI runtime or API is unavailable, enrichment is **blocked** or
   **not run**, even if Bronze loading or the manual fallback succeeded.
   A missing Silver table is not evidence of a successful enrichment.
