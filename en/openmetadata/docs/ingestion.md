# Ingesting Metadata of the Data Platform and Lightdash

This section describes how to ingest the metadata of the data platform (`data-platform/`) and Lightdash (`lightdash/`) from the OpenMetadata UI.

## Prerequisites

Start the following in this order. Through `docker-compose.override.yml`, the OpenMetadata server and ingestion (Airflow) join the shared network `openmetadata-demo`, so they can connect to the Postgres of the data platform and to Lightdash.

1. `docker network create openmetadata-demo` (first time only)
2. Data platform (`docker compose up --detach` in `data-platform/`)
3. Lightdash (`docker compose up --detach` in `lightdash/`)
4. OpenMetadata (`docker compose up --detach` in this directory)

## 1. Ingesting the Data Platform (Postgres)

### Creating the Database Service

From Settings > Services > Databases, add a Postgres service.

| Item | Value |
| --- | --- |
| Service Type | Postgres |
| Username | `openmetadata` |
| Auth Mechanism / Password | Basic Auth / `openmetadata` |
| Host and Port | `data_platform_postgres:5432` |
| Database | `dwh` |

The `openmetadata` user is a read-only user that is created when the Postgres of the data platform starts for the first time (`data-platform/postgres/init/01_openmetadata_user.sql`).

Save the service after confirming that the connection test (Test Connection) succeeds. The connection test also checks whether the query history (`pg_stat_statements`) can be retrieved. Since the Postgres of the data platform has `pg_stat_statements` enabled, you can also add ingestion of usage (Usage) and of lineage (Lineage) from queries.

### Metadata Ingestion

Add a metadata ingestion (Metadata Ingestion) to the created service, then deploy and run it. You can keep the default settings. The staging and intermediate models are views. Views are ingested by default, because the ingestion setting `includeViews` is enabled by default.

The following schemas are ingested.

| Schema | Contents |
| --- | --- |
| `raw_webapp`, `raw_ga`, `raw_crm` | Raw tables that hold the export files |
| `staging`, `intermediate`, `marts` | dbt models |

### dbt Ingestion

After the metadata ingestion completes, add a dbt ingestion (dbt Ingestion) to the same service, then deploy and run it. For the dbt Configuration Source, select Local, and specify the following paths.

| Item | Path |
| --- | --- |
| dbt Catalog File Path | `/opt/dbt-artifacts/catalog.json` |
| dbt Manifest File Path | `/opt/dbt-artifacts/manifest.json` |
| dbt Run Results File Path | `/opt/dbt-artifacts/run_results.json` |

The dbt artifacts of the data platform (`data-platform/dbt/target/`) are mounted read-only at `/opt/dbt-artifacts`. Through the dbt ingestion, the model descriptions, tags, lineage, and SQL, as well as the dbt tests and their results, are reflected in OpenMetadata.

## 2. Ingesting Lightdash

### Creating an API Key

Log in to Lightdash (http://localhost:8090, `admin@example.com` / `lightdash123`). Then, create an API key (personal access token) from Personal access tokens in the user settings.

### Creating the Dashboard Service

From Settings > Services > Dashboards, add a Lightdash service.

| Item | Value |
| --- | --- |
| Service Type | Lightdash |
| Host and Port | `http://lightdash:8090` |
| API key | The personal access token you created |
| Project UUID | The UUID of the Lightdash project "EC Site Analytics" |
| Space UUID | The UUID of the Lightdash space "EC Site Analytics" |

The project UUID and the space UUID are output in the log of the Lightdash setup.

```bash
docker logs lightdash_setup
```

Save the service after confirming that the connection test succeeds. Then, add a metadata ingestion and run it. The dashboard "EC Site KPI" in the space and its charts are ingested.

The Lightdash connector in OpenMetadata 2.0.3 does not create lineage from dashboards and charts to tables. For the steps to add lineage manually, see [dashboard-lineage.md](dashboard-lineage.md).
