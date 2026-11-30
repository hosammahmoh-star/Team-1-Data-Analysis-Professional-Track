# 02_sql_database

The SQL Server database for the DataCo Smart Supply Chain project. It loads the cleaned CSV
files produced by `01_Python_Cleaning`, models them as a small star schema, and adds four views
that the report, the Power BI dashboard and the web app all read from.

Database name: `SupplyChain_DB`.

## Run order

| # | File | What it does |
|---|------|--------------|
| 1 | `SQLQuery1.sql` | Creates `SupplyChain_DB` if it does not exist. |
| 2 | `01_create_tables.sql` | Creates the seven tables with their primary and foreign keys. |
| 3 | `SupplyChain_staging_bulk_import.sql` | Creates `stg_dataco` and `stg_logs`, then bulk-loads the two cleaned CSVs into them. |
| 4 | `02_load_data.sql` | Fills the four dimensions, the two fact tables and `web_logs` from the staging tables. |
| 5 | `03_create_indexes.sql` | Adds the indexes on the fact tables and on `web_logs`. |
| 6 | `veiw 4.sql` | Creates the four views. |
| 7 | `04_final_check.sql` | The OTIF summary by shipping mode, and the monthly ranking with a rolling three-month average. |
| 8 | `0_check_staging.sql` | Row counts for the two staging tables. |
| 9 | `quick check.sql` | Row counts for all seven tables, plus how many log rows have no product or no category. |

Steps 8 and 9 are checks, not part of the build. Run them any time after step 4.

The files keep the names the team gave them; the number in front of each one is its place in
the run order. Step 7 is the one file that was edited: its two rate calculations now divide by
the in-full count instead of the order count.

## Before you run it

1. SQL Server with SQL Server Management Studio. Step 1 creates the database.
2. The two cleaned files from `01_Python_Cleaning`: `DataCo_cleaned.csv` and
   `tokenized_access_logs_cleaned.csv`.
3. Step 3 has two `BULK INSERT` lines pointing at `C:\SupplyChain_DB\...`. Change both to the
   folder that holds the two CSVs on your machine. That is the only edit needed.
4. `BULK INSERT` reads files from the machine running SQL Server. If the server is not on your
   own PC, put the CSVs where the server can see them.

These files do not include a reset. To rebuild from scratch, drop the database and start again
from step 1. That deletes the seven tables and the four views, so only do it when you mean to:

```sql
USE master;
DROP DATABASE SupplyChain_DB;
```

## Tables

Four dimensions, two fact tables and one log table:

`dim_department`, `dim_category`, `dim_product`, `dim_customer`, `fact_orders`,
`fact_order_items`, `web_logs`.

`fact_orders` holds one row per order, `fact_order_items` one row per product line in an order,
and `web_logs` one row per line of the access logs. The dimensions keep the names and prices
that would otherwise repeat on every row.

All seven tables are also exported as CSV in one Drive folder:
[sql](https://drive.google.com/drive/folders/1PB7AytZify2WRLd5TiGy-SSODw6HfMIG). That copy is
useful for opening the data without rebuilding the database, and for checking a load against the
live table. It is the exported result of the scripts above, not a replacement for them.

## Views

| View | What it answers |
|------|-----------------|
| `vw_orders_enriched` | One row per order with its customer, product and shipping attributes, plus `is_on_time`, `is_in_full` and `is_otif`. Every other view is built on this one. |
| `vw_otif_summary` | On-time, in-full and OTIF rates by month, shipping mode, market, region and country. |
| `vw_bottlenecks` | The worst geographies and the worst products by OTIF miss rate, with a minimum of 30 orders so a single order cannot top the list. |
| `vw_web_funnel` | Views and add-to-cart counts per product and category from the access logs. |

OTIF is calculated on valid orders only: canceled and suspected-fraud orders are excluded. An
order is OTIF when it arrives on time and in full, so `is_otif = is_on_time AND is_in_full`.
Every rate divides by the in-full count, never by the raw order count. The one exception is
`in_full_rate_pct` in `vw_otif_summary`, which is by definition in-full orders divided by all
orders.

## What you should see

After step 4, `stg_dataco` holds 180,519 rows and `stg_logs` 466,728.

Across the project the valid-order population is 62,897 of 65,752 orders: 57.3% late, 42.7% on
time, an average delay of 0.93 days, and 4.3% of orders canceled.

## Status

The table design, the load scripts and the queries are the team's own work. The view
definitions were reviewed line by line and the OTIF denominators corrected to the definition
above. The numbers quoted here come from the cleaned data. The scripts were not executed on a
SQL Server instance as part of that review, so the first run on a new machine is the real test.

## Where the data goes next

`04_PowerBI_Dashboard` and `05_Interactive_Web_App` read the same tables and views, so a change
to a view here changes the numbers there too.
