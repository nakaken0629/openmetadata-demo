#!/usr/bin/env bash
# Loads the export files (CSV files under /sources) into the raw tables in Postgres.
# On each run, empties the raw tables and reloads all files (full refresh).
# The connection target is specified with the environment variables PGHOST / PGUSER / PGPASSWORD / PGDATABASE.
set -euo pipefail

SOURCES_DIR=/sources

psql -v ON_ERROR_STOP=1 --quiet -f /loader/tables.sql

# Takes a <table> <file> pair and outputs SQL that runs \copy and updates _source_file
copy_sql() {
    local table=$1 file=$2
    echo "\\copy ${table} ($(head -n 1 "${file}")) from '${file}' with (format csv, header true)"
    echo "update ${table} set _source_file = '$(basename "${file}")' where _source_file is null;"
}

{
    echo "truncate raw_webapp.customers, raw_webapp.orders, raw_webapp.payments, raw_ga.events, raw_crm.contacts, raw_crm.inquiries, raw_crm.campaigns;"
    for name in customers orders payments; do
        copy_sql "raw_webapp.${name}" "${SOURCES_DIR}/webapp/${name}.csv"
    done
    for file in "${SOURCES_DIR}"/ga/events_*.csv; do
        copy_sql raw_ga.events "${file}"
    done
    for name in contacts inquiries campaigns; do
        copy_sql "raw_crm.${name}" "${SOURCES_DIR}/crm/${name}.csv"
    done
} | psql -v ON_ERROR_STOP=1 --quiet --single-transaction

psql --quiet --no-align --tuples-only -c "
select table_schema || '.' || table_name || ': ' || (xpath('/row/c/text()', query_to_xml('select count(*) as c from ' || table_schema || '.' || table_name, false, true, '')))[1]::text || ' rows'
from information_schema.tables
where table_schema like 'raw\_%'
order by 1"
