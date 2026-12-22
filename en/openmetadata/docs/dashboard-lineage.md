# Manually Editing Lineage for Dashboards and Charts

This section describes how to manually add lineage from the tables referenced by the dashboards and charts ingested from Lightdash.

## Background

The Lightdash connector in OpenMetadata 2.0.3 ingests dashboards and charts, but it does not create lineage from them to the tables they reference (the lineage creation process is not implemented in the connector). As a result, the dashboards and charts have no lineage right after ingestion, and you cannot trace from a table to "which dashboards use it".

On the other hand, lineage between tables (raw → staging → intermediate → marts) is created by the dbt ingestion. By manually adding lineage to the charts and dashboards, you can trace everything from the raw tables that hold the export files to the dashboards.

```
raw_* → staging → intermediate → marts tables → charts → dashboards
└──────────── created by dbt ingestion ─────────┘ └──── added manually ────┘
```

## Lineage to Add

The sample charts from Lightdash (created by `lightdash/setup/setup.py`) reference the following marts tables. In addition to the table that the Lightdash Explore is based on, a chart also references the table of a joined dimension when it uses a dimension from that table.

| Upstream (table) | Downstream (chart) | Note |
| --- | --- | --- |
| `marts.fct_orders` | Monthly Revenue | |
| `marts.fct_orders` | Revenue by Membership Rank | |
| `marts.dim_customers` | Revenue by Membership Rank | Uses the membership rank (`membership_rank`) through a join |
| `marts.fct_sessions` | Conversion Rate by Campaign | |
| `marts.dim_campaigns` | Conversion Rate by Campaign | Uses the campaign name (`campaign_name`) through a join |
| `marts.fct_inquiries` | Inquiries by Category | |

Next, add lineage from each chart to the dashboard.

| Upstream (chart) | Downstream (dashboard) |
| --- | --- |
| Monthly Revenue | EC Site KPI |
| Revenue by Membership Rank | EC Site KPI |
| Conversion Rate by Campaign | EC Site KPI |
| Inquiries by Category | EC Site KPI |

In OpenMetadata, the charts and dashboards from Lightdash use their UUIDs as names (the last part of the FQN), and the names in Lightdash become their display names. Search for them by display name, both in search and on the screen.

## Editing in the UI

1. Open the upstream table (for example, `marts.fct_orders`) and display the Lineage tab. The lineage between tables created by the dbt ingestion is shown.
2. Switch to lineage edit mode.
3. Search for the downstream chart to add (for example, Monthly Revenue) and add it to the lineage diagram.
4. Drag from the right edge (downstream side) of the table node to the left edge (upstream side) of the chart node, and connect them with an edge.
5. Likewise, add an edge from the chart to the dashboard.
6. Exit edit mode.

After you add all the lineage in the tables above, open the Lineage tab of the dashboard (EC Site KPI), follow the upstream direction, and confirm that it connects to the raw tables.

If you select an added edge, you can delete it or edit its description.

## Adding Lineage with the API

If you need to add many lineage edges, or you add the same lineage each time you recreate the environment, use the API. Lineage is added with `PUT /api/v1/lineage`. Specify the ID and type of the upstream entity (`fromEntity`) and the downstream entity (`toEntity`). When you specify `Manual` for `lineageDetails.source`, the lineage is recorded as lineage added manually.

```json
{
  "edge": {
    "fromEntity": {"id": "<table ID>", "type": "table"},
    "toEntity": {"id": "<chart ID>", "type": "chart"},
    "lineageDetails": {"source": "Manual"}
  }
}
```

Get the entity IDs by specifying the FQN.

| Entity | API to get it | Example FQN |
| --- | --- | --- |
| Table | `GET /api/v1/tables/name/{fqn}` | `<database service name>.dwh.marts.fct_orders` |
| Chart | `GET /api/v1/charts/name/{fqn}` | `<dashboard service name>.<UUID of the Lightdash chart>` |
| Dashboard | `GET /api/v1/dashboards/name/{fqn}` | `<dashboard service name>.<UUID of the Lightdash dashboard>` |

Calling the API requires an OpenMetadata access token. Use a bot token (Settings > Bots) or a personal access token (on the user's profile page), and specify it in the `Authorization: Bearer <token>` header.

The following is an example with curl.

```bash
OM=http://localhost:8585/api/v1
TOKEN=<access token>

TABLE_ID=$(curl -s -H "Authorization: Bearer ${TOKEN}" \
  "${OM}/tables/name/<database service name>.dwh.marts.fct_orders" | jq -r .id)
CHART_ID=$(curl -s -H "Authorization: Bearer ${TOKEN}" \
  "${OM}/charts/name/<dashboard service name>.<UUID of the chart>" | jq -r .id)

curl -s -X PUT "${OM}/lineage" \
  -H "Authorization: Bearer ${TOKEN}" -H "Content-Type: application/json" \
  -d "{\"edge\": {
        \"fromEntity\": {\"id\": \"${TABLE_ID}\", \"type\": \"table\"},
        \"toEntity\": {\"id\": \"${CHART_ID}\", \"type\": \"chart\"},
        \"lineageDetails\": {\"source\": \"Manual\"}
      }}"
```

To delete lineage, use `DELETE /api/v1/lineage/{upstream type}/{upstream ID}/{downstream type}/{downstream ID}`.

## Notes

- Manually added lineage is not linked to the definitions in Lightdash. If you change the tables that a chart references in Lightdash, update the lineage manually as well.
- If you recreate a chart or dashboard in Lightdash, its UUID changes, and OpenMetadata ingests it as a different entity. In that case, add the lineage again.
