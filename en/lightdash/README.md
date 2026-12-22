# Lightdash

Configuration for running the BI tool Lightdash on local Docker. Lightdash references the dbt project of the data platform (`data-platform/`).

## Version

- Lightdash: 2.565.0

`docker-compose.yml` is based on the official repository's [docker-compose.yml](https://github.com/lightdash/lightdash/blob/2.565.0/docker-compose.yml). The following changes have been made.

- Replaced object storage from MinIO with [SeaweedFS](https://github.com/seaweedfs/seaweedfs) (Apache License 2.0)
- Did not build the headless browser. Uses the same image as the official `Dockerfile.headless-browser` (`ghcr.io/browserless/chromium:v2.49.0`) directly
- Fixed image versions
- Changed the port from 8080 to 8090 (to avoid a conflict with Airflow in OpenMetadata)
- Mounts the dbt project of the data platform and joins the `openmetadata-demo` network
- Removed unused environment variables (SSO, Slack, AI, etc.)
- Set the project name explicitly to `openmetadata-demo-lightdash` (if it stays `lightdash`, which is derived from the directory name, the volume names would collide with other Lightdash environments)

## Structure

| Container | Overview |
| --- | --- |
| `lightdash` | Lightdash itself |
| `lightdash_db` | Database (Postgres) that stores the metadata of Lightdash itself |
| `lightdash_seaweedfs` | S3-compatible object storage (stores query results and export files) |
| `lightdash_seaweedfs_init` | Creates the bucket in SeaweedFS. Exits when done |
| `lightdash_headless_browser` | Headless browser used for PDF and image export and scheduled delivery |
| `lightdash_setup` | Performs the initial setup (creates the admin user, organization, and project, and compiles the dbt project). Exits when done |

Lightdash images are provided only for amd64. On Apple Silicon Macs, they run under emulation (with Colima, set `binfmt: true` or `rosetta: true`).

## Prerequisites

- The data platform (`data-platform/`) is running
- The `openmetadata-demo` network has been created (`docker network create openmetadata-demo`)

## Startup

Run the following in this directory.

```bash
docker compose up --detach
```

## Access

| Service | URL | Username | Password |
| --- | --- | --- | --- |
| Lightdash | http://localhost:8090 | admin@example.com | lightdash123 |

## Initial Setup

At startup, setup (`setup/setup.py`) uses the Lightdash API to create the admin user, the organization, the project, and the sample charts and dashboard with the settings below. Items that already exist are skipped, so the result is the same no matter how many times you start it. At the end, setup refreshes (compiles) the dbt project, so changes to the dbt project are reflected on every startup.

| Item | Value |
| --- | --- |
| Organization | EC Analytics |
| Project | EC Site Analytics |
| dbt connection | dbt local server (the data platform's dbt project mounted at `/usr/app/dbt`, dbt v1.12) |
| Warehouse | PostgreSQL (host `data_platform_postgres`, port 5432, database `dwh`, user `dwh`, schema `marts`) |
| Space | EC Site Analytics |
| Charts | Monthly Revenue, Revenue by Membership Rank, Conversion Rate by Campaign, Inquiries by Category (all bar charts) |
| Dashboard | EC Site KPI (places the four charts above) |

At the end of the setup log, the UUIDs of the project and the space are printed. You use them when you create the Lightdash service in OpenMetadata.

Lightdash does not write to the `target/` directory of the mounted dbt project, so it does not affect the dbt artifacts that the data platform outputs (the ones ingested into OpenMetadata).

If you change the dbt project while Lightdash is running, run setup again to reflect the changes.

```bash
docker compose run --rm setup
```

## Stopping and Removing

```bash
docker compose stop            # Stop (data is kept)
docker compose down            # Remove containers (data is kept)
docker compose down --volumes  # Also remove data (named volumes)
```
