-- Read-only user for OpenMetadata to ingest metadata.
-- Runs only when the Postgres data directory is initialized (on the first startup).

create role openmetadata with login password 'openmetadata';
grant connect on database dwh to openmetadata;

-- The loader and dbt create schemas, tables, and views as the dwh user.
-- Allow the openmetadata user to read the schemas and tables (including views) created by the dwh user from now on.
alter default privileges for role dwh grant usage on schemas to openmetadata;
alter default privileges for role dwh grant select on tables to openmetadata;

-- OpenMetadata gets the executed queries from pg_stat_statements and creates usage and lineage.
-- pg_stat_statements is loaded by specifying it in shared_preload_libraries in docker-compose.yml.
-- The pg_read_all_stats role is required to read the query text run by other users (dwh).
create extension if not exists pg_stat_statements;
grant pg_read_all_stats to openmetadata;
