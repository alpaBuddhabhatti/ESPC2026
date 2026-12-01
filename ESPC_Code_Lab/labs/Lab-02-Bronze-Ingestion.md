# Lab 2 — Full Bronze ingestion

Complete Lab 1 first. Use your own DEV workspace only. Full load replaces target data and schema; never rerun after incremental ingestion.

## Step 1 — Download files

- [Bronze setup notebook](../notebooks/nb_espc26_retail_bronze_setup.ipynb)
- [Pipeline ZIP](../pipeline_templates/pl_espc26_ingest_retail.zip) (keep compressed)

## Step 2 — Create your Lakehouse connection

1. In Fabric, open **Settings** > **Manage connections and gateways**, and
   select **New connection**.
2. Select **Lakehouse**. If prompted, select your development workspace and
   `lh_espc26_retail`.
3. Name the connection `ESPC26_RetailLakehouse_Conn_<suffix>`, using your
   workspace suffix. Select **OAuth 2.0** and sign in with your own account.
4. Set the privacy level to **Organizational** and select **Navigate using
   full hierarchy**. Leave the gateway, V-Order compression, SQL analytics
   endpoint synchronization, code-first access, and **Disable AI context
   storage** options unchecked.
5. Save the connection and confirm its status is **Online**. If sign-in is
   blocked, allow popups for `app.powerbi.com` and retry **Edit credentials**.
   Do not use another attendee's connection.

## Step 3 — Prepare the control and audit tables

The [setup notebook](../notebooks/nb_espc26_retail_bronze_setup.ipynb) is
for a new attendee Lakehouse. Do not use it to reset an existing workshop or
production Lakehouse.
It creates the configuration and audit tables and loads the source settings;
the pipeline uses those tables to decide what to load and where to log results.

1. In your development workspace, select **More** (...) > **Import** >
   **Notebook** > **From this computer**. Select **Upload**, and choose the
   downloaded setup notebook.
2. Open the notebook. Select **Add data items** > **From OneLake catalog**.
   Select `lh_espc26_retail` in your workspace and select **Add**. In the
   explorer, open its **More options** menu and select **Set as default
   lakehouse**.
3. Check that the notebook points to your Lakehouse and that
   `Files/source/retail/ingestion_config.csv` is present.
4. Select **Run all** or run the cells in order using the run button beside
   each cell. Wait for the output and check each cell for an error. The setup
   checks for existing Bronze targets and refuses to replace existing
   configuration or log tables. The counts table is created only if absent.
5. Confirm the notebook reports 13 configuration rows and 11 active rows.
   If a cell fails, stop and inspect the error and existing tables. The setup
   is not transactional, so a partially created table may need review; do not
   delete tables or rerun blindly.

## Step 4 — Import and rebind the pipeline

1. In your development workspace, create a **Data pipeline** named
   `pl_espc26_ingest_retail`. Start with a blank pipeline: importing a
   template into a pipeline with existing activities can create name
   collisions.
2. On the pipeline **Home** ribbon, select **Import** and choose
   `pl_espc26_ingest_retail.zip`. In the template preview, select your own
   online `ESPC26_RetailLakehouse_Conn_<suffix>` when prompted. Select your
   workspace's `lh_espc26_retail` for the Lakehouse parameter and complete
   the import.
3. Open `ForEachSource`. If `PromoteStagedToBronze` appears in the loop,
   remove that activity. It is not part of the Copy-based design. Do not
   delete the notebook or Lakehouse data.
4. Open `ReadConfig` > **Settings**. Select your online Lakehouse
   connection, your development workspace, and your `lh_espc26_retail`.
   Check its query and **First row only** setting in the next section.
5. In `ForEachSource`, open `CopyCsvToBronze` and check both **Source** and
   **Destination**. Select your own Lakehouse connection, workspace, and
   Lakehouse on both sides. Keep the existing dynamic filename, path,
   target schema, and target table expressions.
6. In the same loop, check the **Source** and **Destination** connections
   for each of these Copy activities. Rebind both sides to your Lakehouse
   and online connection without replacing their existing queries, mappings,
   or dynamic expressions:

   * `WriteSuccessCounts`: destination `audit.ingestion_counts`
   * `WriteSuccessAudit`: destination `audit.ingestion_runs`
   * `WriteCopyFailureLog`: destination `audit.ingestion_runs`
   * `WriteCountFailureLog`: destination `audit.ingestion_runs`

7. Check the pipeline for references to another workspace, Lakehouse,
   connection, or notebook. Run **Validate**, resolve any errors, and save.
   The template parameter alone does not update every source binding. Do not
   run if any reference remains unclear or points outside your workspace.

To edit an activity, select its box on the pipeline canvas, then select the
named tab, such as **Settings**, **Source**, or **Destination**, in the
activity pane. To see the activities inside `ForEachSource`, open the loop.
Return to the main canvas after checking the loop.

Do not edit connection IDs in Notepad as a substitute for checking each
binding in Fabric. The template includes workspace and Lakehouse references
as well as connection IDs.

### Skip previously processed files

In `ReadConfig`, choose your online Lakehouse connection, select **T-SQL
Query (Preview)**, clear **First row only**, and verify the query is:

```sql
SELECT c.*
FROM config.ingestion_sources AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM audit.ingestion_runs AS r
    WHERE r.config_id = c.config_id
      AND r.source_file = c.source_file
      AND r.target_schema = c.target_schema
      AND r.target_table = c.target_table
      AND r.status = 'Succeeded'
)
```

Save the pipeline. This query skips a configured filename only when a matching
successful audit record exists. `FilterActive` then excludes inactive rows.
The query uses exact names, not prefix discovery. To ingest a new file, update
the configuration with its exact filename. Changed content under the same name
is skipped. Run one pipeline at a time; a copy that succeeds but fails to write
its success audit can be retried. SQL endpoint synchronization delays can also
affect the check, so this is not an exactly-once guarantee.

### Dynamic expressions

Use the following expressions with the activity names above:

```text
FilterActive items: @activity('ReadConfig').output.value
FilterActive condition: @equals(toLower(string(item().is_active)),'true')
ForEachSource items: @activity('FilterActive').output.value
Source file: @item().source_file
Target schema: @item().target_schema
Target table: @item().target_table
```

The current pipeline processes active CSV configurations; it does not implement
an Excel or API format switch.

## Step 5 — Run and validate

Confirm all active configurations use `full`. Run once and wait for completion in Output. Record the run ID.

```sql
%%sql
SELECT r.pipeline_run_id, r.config_id, r.source_name, r.status,
       r.start_time_utc, r.end_time_utc, c.rows_read, c.rows_copied
FROM audit.ingestion_runs r
LEFT JOIN audit.ingestion_counts c
  ON r.pipeline_run_id = c.pipeline_run_id AND r.config_id = c.config_id
WHERE r.pipeline_run_id = 'YOUR_SUCCESS_RUN_ID'
ORDER BY r.config_id;
```

Replace `YOUR_SUCCESS_RUN_ID` with the actual run ID. Run the query in a notebook attached to your Lakehouse. Compare rows read and copied with these counts:

| Bronze table                   | Expected rows |
|--------------------------------|--------------:|
| `bronze.orders`                |           120 |
| `bronze.order_items`           |           120 |
| `bronze.products`              |             4 |
| `bronze.customers`             |            60 |
| `bronze.stores`                |             3 |
| `bronze.inventory`             |             6 |
| `bronze.returns`               |             2 |
| `bronze.return_items`          |             2 |
| `bronze.refunds`               |             2 |
| `bronze.inventory_adjustments` |             1 |
| `bronze.campaigns`             |             1 |

Check each Bronze table with `SELECT COUNT(*) FROM bronze.orders;` (change table name), and inspect `_source_file`, `_ingestion_timestamp`, `_pipeline_run_id`. Confirm successful audit records and counts for all eleven sources. Stop on errors; do not blindly retry.

The template has not been tested end to end in a clean workspace. Verify all bindings before running. Optional [failure exercise and activity reference](../Optional_Resources/Bronze-Advanced-Checks.md).

Next: [Lab 2.1 — optional incremental](Lab-02_1-Incremental-Retail.md) or [Lab 3 — Silver](Lab-03-Silver-Transformation.md).
