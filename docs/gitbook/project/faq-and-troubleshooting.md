# FAQ & Troubleshooting

## Common Questions

### Why can't a player open the Police Tablet even though it is in their inventory?

The tablet requires a role when `kolmip_database_requirePoliceAuth` is enabled. Give the unit the police, dispatcher or EMS role in Eden or Zeus.

### Why aren't all AI civilians visible in the Police Tablet?

Records are created on demand to keep the server fast. A civilian appears after a check or when a mission maker configures the person. With encounter registration disabled, only configured people appear.

## Diagnostics & Bug Reports

- Enable `kolmip_database_debug` in CBA Settings to log database operations to the RPT file.
- Include both **client** and **server** `.rpt` logs when opening an issue on GitHub.
