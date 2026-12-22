# OpenMetadata

Settings for running OpenMetadata itself on local Docker.

These settings follow the steps in the [official documentation (Local Docker Deployment)](https://docs.open-metadata.org/v2.0.x/quick-start/local-docker-deployment).

## Version

- OpenMetadata: 2.0.3
- DB: MySQL

`docker-compose.yml` is the file distributed in the official release, placed without any modifications.

```bash
curl -sL -o docker-compose.yml https://github.com/open-metadata/OpenMetadata/releases/download/2.0.3-release/docker-compose.yml
```

`docker-compose.override.yml` makes the following changes to the official settings.

- Replaces the MySQL data directory with a named volume (see [docs/docker-compose-override.md](docs/docker-compose-override.md) for the reason)
- Joins the server and ingestion to the `openmetadata-demo` network, which is shared with the data platform and Lightdash
- Mounts the dbt artifacts of the data platform (`../data-platform/dbt/target`) into ingestion as `/opt/dbt-artifacts`, read-only

For the steps to ingest metadata from the data platform and Lightdash, see [docs/ingestion.md](docs/ingestion.md).

## Prerequisites

- Docker 20.10.0 or later
- Docker Compose v2.1.1 or later
- Resources allocated to Docker: 6 GiB or more of memory and 4 or more vCPUs
- The `openmetadata-demo` network has been created (`docker network create openmetadata-demo`)

## Startup

Run the following in this directory.

```bash
docker compose up --detach
```

The following containers start. `execute_migrate_all` runs the DB migration and exits when it is complete.

- `openmetadata_server`
- `openmetadata_ingestion`
- `openmetadata_elasticsearch`
- `openmetadata_mysql`

## Access

| Service | URL | Username | Password |
| --- | --- | --- | --- |
| OpenMetadata UI | http://localhost:8585 | admin@open-metadata.org | admin |
| Airflow (Ingestion) | http://localhost:8080 | admin | admin |

MySQL (3306), Elasticsearch (9200 / 9300), and the OpenMetadata admin port (8586) are also published to the host.

## Stopping and Removing

```bash
docker compose stop            # Stop (data is kept)
docker compose start           # Start again
docker compose down            # Remove containers (data is kept)
docker compose down --volumes  # Also remove named volumes
```

The MySQL data is stored in a named volume (`openmetadata_db-data`) by `docker-compose.override.yml`, so `docker compose down --volumes` completely resets it.
