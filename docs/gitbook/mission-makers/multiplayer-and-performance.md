# Multiplayer & Performance

## Server-Authoritative Design

<!-- TODO: Explain that person/vehicle/dispatch records live on the server in `missionNamespace` for the duration of the mission and clients receive only requested or relevant updates. -->

## Join-in-Progress (JIP)

<!-- TODO: Document how JIP players receive police/dispatch marker/status synchronization without transferring the entire database. -->

## Registration & Spawn Performance

- **On-Demand Registration:** Unconfigured AI units and vehicles are not added to the database until configured or encountered (when `kolmip_database_enableEncounterRegistration` is enabled).
- **Civilian Spawner Optimization:** <!-- TODO: Document proximity-based activation (`SpawnOnlyWhenPlayerInRange` / `PlayerDetectionRange`), staggered spawn/despawn queues, and `MinPlayerSpawnDistance`. -->
