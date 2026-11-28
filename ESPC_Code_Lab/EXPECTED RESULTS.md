---
title: ESPC V7 Expected Results
description: Authoritative fixture counts and benchmark values for the ESPC V7 workshop
author: Alpa Buddhabhatti
ms.date: 2026-11-24
ms.topic: reference
keywords:
  - ESPC 2026
  - expected results
  - validation
estimated_reading_time: 5
---

## Purpose

Use these values after the local data audit, Silver transformation, Gold notebook, Warehouse materialisation, and AI benchmark.

These values apply to the original clean snapshot, not to Bronze after Lab 02_1
appends change history. In the DEV happy path, Bronze orders and order items
each reached 121 rows and refunds reached 3 rows. A standalone Silver run
produced 121 orders, 121 order items and two refunds, with refund 2 completed
at version 2. A later DEV parent run and its Silver activity succeeded.
Post-run checks confirmed those Silver counts, zero null or duplicate business
keys across all eleven tables, and zero quarantine rows. Updated Gold results
have not been verified.

## Source fixture counts

| Source | Expected rows |
|---|---:|
| `orders.csv` | 120 |
| `order_items.csv` | 120 |
| `products.csv` | 4 |
| `customers.csv` | 60 |
| `stores.csv` | 3 |
| `inventory.csv` | 6 |
| `returns.csv` | 2 |
| `return_items.csv` | 2 |
| `refunds.csv` | 2 |
| `inventory_adjustments.csv` | 1 |
| `campaigns.csv` | 1 |
| `customer_feedback.csv` | 8 |

`customer_feedback.csv` is not part of the eleven-source operational ingestion configuration.

## Revenue benchmark

| Period | Category | Net revenue |
|---|---|---:|
| September 2025 | Electronics | £981,000 |
| September 2026 | Electronics | £585,000 |
| Difference | Electronics | -£396,000 |
| Percentage change | Electronics | -40.367% |

Use 40.4% after display rounding.

## Product totals

| Product | Sold quantity | Net revenue |
|---|---:|---:|
| Laptop | 750 | £750,000 |
| Tablet | 500 | £500,000 |
| Monitor | 316 | £316,000 |

The fourth product is present in the source fixture but does not contribute to the September order-item fixture.

## Returns and refunds

| Check | Expected result |
|---|---|
| Returned quantity | 2 |
| Refund records | 2 |
| Completed refund value | £1,000 |
| Pending refund value | £1,000 |
| Inventory adjustments | 1 |

## Inventory risk

Two product-store combinations are below their reorder point:

| Store | Product | On hand | Reorder point |
|---:|---:|---:|---:|
| 1 | 1 | 20 | 50 |
| 2 | 2 | 40 | 50 |

## Integrity checks

The supplied fixture passes these checks:

* Manifest counts match every operational CSV
* All configured business keys are unique
* All configured child-to-parent relationships are valid
* Revenue reconciles to the £981,000 and £585,000 story values
* All four deterministic notebook files pass Python syntax parsing

## Runtime-dependent results

Do not publish expected AI-generated wording. Validate AI Functions and agent responses semantically:

* Correct metric and time period
* Numeric values reconcile with SQL
* Evidence is separated from hypotheses
* Recommendations remain pending human review
* Unsupported claims are rejected or identified as uncertain

