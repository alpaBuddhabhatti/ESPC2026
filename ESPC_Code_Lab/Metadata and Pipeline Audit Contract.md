---
title: ESPC Metadata and Pipeline Audit Contract
description: Multi-source metadata contract for CSV, Excel, and REST API ingestion
author: Alpa Buddhabhatti
ms.date: 2026-11-26
ms.topic: reference
keywords:
  - Microsoft Fabric
  - metadata-driven ingestion
  - CSV
  - Excel
  - REST API
  - audit
estimated_reading_time: 10
---

## Architecture decision

The workshop uses:

```text
CSV / Excel / REST API
        |
        v
Metadata-driven Data Factory Pipeline
        |
        v
Bronze Lakehouse
        |
        v
Silver Lakehouse
        |
        v
Gold Warehouse
```

The control model is:

```text
config.ingestion_sources
        |
        v
pl_espc26_ingest_retail
        |
        v
bronze.<configured target table>
```

## Control table

Create:

```text
config.ingestion_sources
```

This is a Lakehouse control table. It is not copied through Bronze, Silver, and
Gold.

## Core columns

The fields through `expected_row_count` are present in the supplied CSV.
The setup notebook adds the four validity and timestamp fields at the end of
this table; those fields are not present in the CSV.

| Column | Type | Required | Purpose |
|---|---|---|---|
| `config_id` | `BIGINT` | Yes | Stable configuration identifier |
| `source_name` | `STRING` | Yes | Friendly source name |
| `source_type` | `STRING` | Yes | `FILE` or `API` |
| `file_format` | `STRING` | Conditional | `csv`, `excel`, or `json` |
| `source_file` | `STRING` | File only | CSV or Excel filename |
| `source_path` | `STRING` | File only | Lakehouse source path |
| `target_schema` | `STRING` | Yes | `bronze` |
| `target_table` | `STRING` | Yes | Destination table |
| `load_type` | `STRING` | Yes | `full` or `incremental` |
| `is_active` | `BOOLEAN` | Yes | Pipeline inclusion flag |
| `load_order` | `INTEGER` | Yes | Deterministic processing order |
| `expected_row_count` | `BIGINT` | No | Row-count validation target |
| `effective_from` | `DATE` | No | Configuration validity start |
| `effective_to` | `DATE` | No | Configuration validity end |
| `created_at_utc` | `TIMESTAMP` | Yes | Configuration creation |
| `updated_at_utc` | `TIMESTAMP` | Yes | Configuration update |

## CSV columns

| Column | Type | Required for CSV |
|---|---|---|
| `delimiter` | `STRING` | Yes |
| `has_header` | `BOOLEAN` | Yes |
| `encoding` | `STRING` | No |

The setup notebook maps the CSV's `column_delimiter` and
`first_row_as_header` fields to `delimiter` and `has_header` in the table.

## Excel columns

| Column | Type | Required for Excel |
|---|---|---|
| `worksheet_name` | `STRING` | Yes |
| `excel_range` | `STRING` | No |
| `has_header` | `BOOLEAN` | Yes |

`excel_range` accepts a bounded range such as `A1:F1000`. Null reads the used
range of the configured worksheet.

## API columns

The supplied CSV contains the base URL, endpoint, method, connection,
authentication, pagination type, page size, and next-page fields. The setup
notebook adds the remaining fields below with null values. API ingestion is
not implemented in the current pipeline.

| Column | Type | Required for API |
|---|---|---|
| `api_base_url` | `STRING` | Yes |
| `api_endpoint` | `STRING` | Yes |
| `api_method` | `STRING` | Yes |
| `api_connection_name` | `STRING` | Yes |
| `api_auth_type` | `STRING` | Yes |
| `api_headers_json` | `STRING` | No |
| `api_query_params_json` | `STRING` | No |
| `api_request_body_json` | `STRING` | No |
| `api_response_root` | `STRING` | No |
| `api_pagination_type` | `STRING` | No |
| `api_page_size` | `INTEGER` | No |
| `api_next_page_field` | `STRING` | No |
| `api_timeout_seconds` | `INTEGER` | No |
| `api_retry_count` | `INTEGER` | No |

Never store secrets, tokens, client secrets, usernames, passwords, or private
keys in this table. Store a connection name and authentication type only.

## Pipeline switch design

The switch below is a proposed extension. The current lab pipeline processes
the eleven active CSV sources using a sequential loop; Excel and API branches
are not implemented.

In the rehearsal workspace, `ReadConfig` excludes rows with a matching
`Succeeded` audit record for the configuration ID, exact filename, target
schema, and target table. The pipeline then filters inactive rows. A repeat run
completed successfully after all eleven filenames had success records. The
earlier export included this query; follow Lab 2 to verify it after import.
That export also contained an unwanted, disconnected
`PromoteStagedToBronze` activity. If it is present in the supplied template,
remove it before running; it is not part of the Copy-based design.
The configuration does not discover files by prefix, and changes under an
already successful filename are skipped. Audit failures, concurrent runs, and
SQL endpoint synchronization delays can cause reprocessing, so the check does
not guarantee exactly-once ingestion. A new full-load filename can still
replace the target data and schema.

```text
Read config.ingestion_sources
        |
        v
Filter active and effective rows
        |
        v
ForEach source
        |
        +--> source_type = FILE and file_format = csv
        |       -> CSV Copy Activity
        |
        +--> source_type = FILE and file_format = excel
        |       -> Excel Copy Activity using worksheet and range
        |
        +--> source_type = API
                -> REST/Web Activity
                -> Parse JSON response
                -> Flatten configured root
        |
        v
Append shared lineage
        |
        v
Write configured Bronze table
        |
        v
Reconcile rows and write audit event
```

## Source-specific expressions

Read active configuration:

```text
@activity('ReadConfig').output.value
```

CSV branch:

```text
@and(
  equals(toLower(string(item().source_type)), 'file'),
  equals(toLower(string(item().file_format)), 'csv')
)
```

Excel branch:

```text
@and(
  equals(toLower(string(item().source_type)), 'file'),
  equals(toLower(string(item().file_format)), 'excel')
)
```

API branch:

```text
@equals(toLower(string(item().source_type)), 'api')
```

Dynamic common values:

```text
Source file: @item().source_file
Source path: @item().source_path
Target table: @item().target_table
Target schema: @item().target_schema
```

Dynamic Excel values:

```text
Worksheet: @item().worksheet_name
Range: @item().excel_range
```

Dynamic API values:

```text
Base URL: @item().api_base_url
Endpoint: @item().api_endpoint
Method: @item().api_method
Connection: @item().api_connection_name
```

## Pipeline resource names

| Resource | Name |
|---|---|
| Pipeline | `pl_espc26_ingest_retail` |
| Configuration reader | `ReadConfig` |
| Active filter | `FilterActive` |
| Source loop | `ForEachSource` |
| CSV copy | `CopyCsvToBronze` |
| Excel copy | `CopyExcelToBronze` |
| API copy | `CopyApiToBronze` |
| Success audit | `WriteSuccessAudit` |
| Successful counts | `WriteSuccessCounts` |
| Copy failure log | `WriteCopyFailureLog` |
| Counts-write failure log | `WriteCountFailureLog` |

## Workshop configuration

Execute eleven CSV rows as the required lab.

Include two inactive reference rows:

| `source_name` | `source_type` | `file_format` | Purpose |
|---|---|---|---|
| `retail_excel_example` | `FILE` | `excel` | Worksheet and range pattern |
| `sales_api_example` | `API` | `json` | REST and pagination pattern |

These examples remain inactive until a stable Excel file or API endpoint is
provided.

## Audit tables

Use two Lakehouse tables:

```text
audit.ingestion_runs
audit.ingestion_counts
```

`audit.ingestion_runs` records terminal success and failure status for each
source, with the run and configuration identifiers and timestamps:

```text
audit_id
pipeline_run_id
pipeline_name
config_id
source_name
source_type
source_file
target_schema
target_table
start_time_utc
end_time_utc
rows_copied
expected_row_count
status
error_code
error_message
created_at_utc
rows_read
```

`audit.ingestion_counts` holds the successful Copy activity's `rows_read` and
`rows_copied`, along with `pipeline_run_id`, `config_id`, source and target
names, and `recorded_at_utc`. Join the two tables on `pipeline_run_id` and
`config_id`. The existing log-table count columns remain for compatibility
with previous runs; new counts belong in the separate counts table.

In a controlled missing-file test, the orders failure log was written, later
source activities continued, and the overall run and loop reported Failed.
A query found one failed log and ten successful logs, with ten count records
matching the configured expected counts and no count record for orders. The
final conditional failure activity was not observed to run because the loop
itself failed. The current failure message directs users to Fabric activity
details, and `audit_id` is
not populated; use `pipeline_run_id` and `config_id` for correlation.
An unavailable audit destination cannot record its own failure; inspect
Fabric activity details for audit-write errors. Do not store request bodies,
headers, or credentials in audit records.

## Environment workspaces

```text
ESPC26_Retail_AI_DEV_<suffix>
ESPC26_Retail_AI_TST_<suffix>
ESPC26_Retail_AI_PRD_<suffix>
```

Keep resource names stable across workspaces. Resolve environment-specific file
paths, API connection names, and credentials through deployment rules.

## Final LH-LH-WH flow

```text
config.ingestion_sources
        |
        v
CSV / Excel / API Pipeline
        |
        v
lh_espc26_retail.bronze
        |
        v
lh_espc26_retail.silver
        |
        v
wh_espc26_retail.gold
        |
        v
Data Agent / Foundry
```
