# Multiplayer & Performance

## Server-Authoritative Design

Person, vehicle and incident records exist only on the server and last until the mission ends. Clients ask for what they need, and the server checks who sent the request and which fields may be changed.

- Search results contain only the data for the list. The full record is sent when it is opened.
- An edit sends only the changed fields, so two officers can work on one record.
- Change notices go only to players with an open tablet.
- Dispatch sends only changed incidents.
- The wanted status and danger level of AI are not sent to clients.

## Join-in-Progress (JIP)

A joining player receives their role and the incidents they may see. The database is not copied to them.

## Registration & Spawn Performance

- **On-Demand Registration:** Unconfigured AI units and vehicles are not added to the database until configured or encountered (when `kolmip_database_enableEncounterRegistration` is enabled).
- **Civilian Spawner Optimization:** People and vehicles can appear only when a player is near. They are created and removed one by one, never closer to a player than the minimum distance.
