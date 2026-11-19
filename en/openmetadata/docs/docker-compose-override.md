# Why docker-compose.override.yml Was Added

## Overview

In the official `docker-compose.yml`, the MySQL data directory `/var/lib/mysql` is bind-mounted to `./docker-volume/db-data` on the host.

```yaml
services:
  mysql:
    volumes:
     - ./docker-volume/db-data:/var/lib/mysql
```

In this repository, `docker-compose.yml` is kept unmodified. Instead, `docker-compose.override.yml` replaces this mount with the named volume `db-data` (its actual name is `openmetadata_db-data`).

```yaml
volumes:
  db-data:
services:
  mysql:
    volumes:
      - db-data:/var/lib/mysql
```

## Background

When OpenMetadata was started with the bind mount on macOS, the DB migration (`execute_migrate_all`) failed with the following error.

```
Got error 168 from storage engine
```

For this reason, we added `docker-compose.override.yml`, which replaces the data directory with a named volume.

## Verification Results

### Verification Environment

- macOS (Apple Silicon)
- Colima (vmType: `vz`, mountType: `virtiofs`)
- Docker Engine 27.4.0
- MySQL 8.0.32 (`docker.getcollate.io/openmetadata/db:2.0.3`)

### Comparison of Bind Mount and Named Volume

| Item | Bind mount | Named volume |
| --- | --- | --- |
| `lower_case_table_names` | 2 | 0 |
| `lower_case_file_system` | 1 | 0 |
| CREATE / ALTER / RENAME with table names containing uppercase letters | Succeeds (file names are saved in lowercase) | Succeeds |

With a bind mount, the following warning is output in the MySQL startup log.

```
[Warning] [MY-010159] [Server] Setting lower_case_table_names=2 because file system for /var/lib/mysql/ is case insensitive
```

The macOS file system (the APFS default setting) is case-insensitive. For this reason, with a mounted data directory, MySQL runs with `lower_case_table_names=2`. This setting differs from the usual behavior on Linux (`0`).

### Reproduction of the Migration

We ran the OpenMetadata 2.0.3 migration with an empty directory bind-mounted, and it completed successfully (exit code 0, 200 tables created in `openmetadata_db`, and the maximum version in `SERVER_CHANGE_LOG` was 2.0.3). Error 168 was not reproduced.

## Cause

The cause of Error 168 has not been identified. Possible causes are listed below. None of them has been verified.

- Data from a previous run that had partially progressed remained in `./docker-volume/db-data`, and rerunning from that state failed
- Differences in the Docker execution environment (the file sharing method)
- A temporary issue on the virtiofs side

Error 168 is a generic internal MySQL error (`HA_ERR_INTERNAL_ERROR`). It can also occur because of inconsistencies in file operations.

## OpenMetadata Issues

We did not find any issue in the OpenMetadata GitHub repository that directly reports Error 168. The related issues are listed below.

| Issue / PR | Content |
| --- | --- |
| [#15177](https://github.com/open-metadata/OpenMetadata/issues/15177) (v1.3.0) | On macOS, MySQL does not start when launched by following the official steps. After the `lower_case_table_names=2` warning, it fails with `Can't change data directory owner to mysql`. Closed without a fix |
| [#17677](https://github.com/open-metadata/OpenMetadata/issues/17677) (v1.5.1) | A re-report of the same problem as #15177. Closed with a guidance to ask the question on Slack |
| [#26048](https://github.com/open-metadata/OpenMetadata/issues/26048) / [PR #27234](https://github.com/open-metadata/OpenMetadata/pull/27234) | If a new installation fails midway, the Flowable tables remain in a partial state, and rerunning does not recover them. Fixed in 2026-04 |

Problems caused by bind mounts on macOS have been reported since v1.3. However, there is no official response, and `docker-compose.yml` still uses a bind mount.

## Conclusion

We have not identified the cause. However, we confirmed that on macOS, MySQL runs with a setting (`lower_case_table_names=2`) that differs from Linux because of file system differences. To avoid problems caused by such differences, the data directory uses a named volume inside the Docker VM.

Because a named volume is used, the MySQL data is deleted by `docker compose down --volumes`.
