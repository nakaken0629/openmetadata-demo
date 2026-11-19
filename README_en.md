# openmetadata-demo

This repository manages the samples used in the OpenMetadata book distributed at Techbookfest 21.

## Structure

The repository is a monorepo consisting of the following three subsystems. All of them run on local Docker.

```
.
├── openmetadata/    # OpenMetadata itself
├── data-platform/   # Sample data platform (dbt) to be ingested into OpenMetadata
└── lightdash/       # Lightdash BI tool (references the dbt project of the data platform)
```

| Directory | Subsystem | Overview |
| --- | --- | --- |
| `openmetadata/` | OpenMetadata | Metadata management platform. Ingests metadata from the data platform and Lightdash |
| `data-platform/` | Data platform | Sample data platform built with dbt |
| `lightdash/` | Lightdash | BI tool on top of the data platform |

## English Version

The English versions of the subsystems are located under `en/`.

- `en/openmetadata/`
- `en/data-platform/`
- `en/lightdash/`

The Japanese README is [README.md](README.md).
