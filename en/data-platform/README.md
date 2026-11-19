# Data Platform

A sample data platform to be ingested into OpenMetadata. It assumes analysis of data from a fictional e-commerce site.

## Assumed Systems

The e-commerce site has three systems. Each one regularly exports its data to files. This project does not build the systems themselves. Instead, the exported files (under `sources/`) serve as the sources of the data platform. The generator prepares the export files at startup (they are not managed by Git).

| System | Overview | Export files |
| --- | --- | --- |
| Web app | Customer-facing e-commerce site | `sources/webapp/` (`customers.csv`, `orders.csv`, `payments.csv`) |
| Google Analytics | Access analysis of the e-commerce site | `sources/ga/events_YYYYMMDD.csv` (daily) |
| CRM | Internal customer management system | `sources/crm/` (`contacts.csv`, `inquiries.csv`, `campaigns.csv`) |

The data in each system is related as follows.

- The web app customer ID (`customers.id`) corresponds to GA's `user_id` (assigned after login at purchase) and to CRM's `contacts.external_customer_id`.
- GA's `transaction_id` corresponds to the web app order ID (`orders.id`).
- GA's `traffic_campaign` corresponds to CRM's `campaigns.utm_campaign`.
- Some members are not registered in the CRM. The CRM also includes prospects who have not registered as members.

## Structure

```
jaffle_shop (GitHub)
   │  generator (fetch and generate)
   ▼
sources/ (export files)
   │  loader
   ▼
Postgres (dwh database)
   ├── raw_webapp ─┐
   ├── raw_ga     ─┼─ dbt ─→ staging → intermediate → marts
   └── raw_crm    ─┘
```

| Container | Overview |
| --- | --- |
| `data_platform_postgres` | DWH (Postgres 17) |
| `data_platform_generator` | Prepares the export files. Exits when done |
| `data_platform_loader` | Loads the export files into the raw tables. Exits when loading is complete |
| `data_platform_dbt` | Builds and tests the models and generates documentation with dbt (dbt-core 1.12 / dbt-postgres 1.11). Exits when done |

On each run, the loader empties the raw tables and then reloads all files. Each raw table has two added columns: the name of the source file (`_source_file`) and the load timestamp (`_loaded_at`).

## dbt Project

The dbt project is in `dbt/`. Models are created in a separate schema for each layer.

| Layer | Schema | Materialization | Models |
| --- | --- | --- | --- |
| staging | `staging` | view | One model per source (raw table), with column names and types cleaned up (`stg_webapp__*`, `stg_ga__events`, `stg_crm__*`) |
| intermediate | `intermediate` | view | `int_sessions` (aggregates GA events by session), `int_order_payments` (aggregates payment amounts per order by payment method) |
| marts | `marts` | table | See the table below |

| marts model | Overview |
| --- | --- |
| `dim_customers` | Customers. A 360-degree customer view that combines web app member data with CRM customer information and aggregated order, session, and inquiry values |
| `dim_campaigns` | Marketing campaigns. Includes the sessions, purchases, and revenue attributed to each campaign |
| `fct_orders` | Orders. Includes the payment amount and the traffic source of the session that made the purchase |
| `fct_sessions` | Visits (sessions) to the e-commerce site |
| `fct_inquiries` | Inquiries |

The not_null test on `dim_customers.contact_id` detects members that are not registered in the CRM (8 members), so it results in a warning (WARN).

The marts models define the metrics used in Lightdash (revenue, order count, conversion rate, etc.) and the joins between models in `config.meta` (`models/marts/_marts__models.yml`).

After `dbt build`, the dbt container runs `dbt docs generate --no-compile` and writes the following artifacts to `dbt/target/`. Without `--no-compile`, `run_results.json` is overwritten by the results of docs generate, and the test results are lost.

| File | Contents |
| --- | --- |
| `manifest.json` | Project definition (models, sources, tests, lineage, descriptions, etc.) |
| `catalog.json` | Table and column information in the DWH |
| `run_results.json` | Results of `dbt build` (including test results) |

To run the dbt commands individually, use the following.

```bash
docker compose run --rm dbt dbt build
docker compose run --rm dbt dbt docs generate --no-compile
```

## Startup

Create the Docker network shared with OpenMetadata and Lightdash (first time only).

```bash
docker network create openmetadata-demo
```

Run the following in this directory.

```bash
docker compose up --detach
```

The generator prepares the export files. After Postgres starts, the loader ingests them. Then dbt builds and tests the models, generates documentation, and exits.

To start again from ingestion, run the following. The generator and loader also run.

```bash
docker compose run --rm dbt
```

## Connection Information

| Item | Value |
| --- | --- |
| Host | `localhost` (from the host) / `data_platform_postgres` (from the `openmetadata-demo` network) |
| Port | 5432 |
| Database | `dwh` |
| Username / Password | `dwh` / `dwh` |
| Read-only user (for OpenMetadata) | `openmetadata` / `openmetadata` |

The read-only user is created by `postgres/init/01_openmetadata_user.sql` on the first start of Postgres. It can read all schemas, tables, and views created by the `dwh` user.

To let OpenMetadata build usage and lineage from the query history, Postgres has the `pg_stat_statements` extension enabled. The read-only user is granted the `pg_read_all_stats` role so that it can view queries run by other users.

## Stopping and Removing

```bash
docker compose stop            # Stop (data is kept)
docker compose down            # Remove containers (data is kept)
docker compose down --volumes  # Also remove data (named volumes)
```

## Preparing the Export Files

The generator runs the following scripts in order. GA refers to the CRM campaigns, so it runs after CRM.

| Script | Overview |
| --- | --- |
| `scripts/fetch_webapp.py` | Fetches the web app export files (skipped if they already exist) |
| `scripts/generate_crm.py` | Generates the CRM export files from the web app data |
| `scripts/generate_ga.py` | Generates the GA export files from the web app data and the CRM campaigns |

The source commit and the random seed are fixed, so the same files are prepared no matter how many times you run it.

## Source of the Sample Data

The web app export files (`sources/webapp/*.csv`) use the seeds (`raw_customers.csv`, `raw_orders.csv`, `raw_payments.csv`) from [dbt-labs/jaffle_shop](https://github.com/dbt-labs/jaffle_shop) (Apache License 2.0), with the file names changed.
