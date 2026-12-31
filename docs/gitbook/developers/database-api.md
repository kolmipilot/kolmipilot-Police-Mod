# Database API

## Overview

The `kolmip_database` addon stores mission-scoped records in `missionNamespace` on the server (`GVAR(tables)`). Clients send requests to one checked entry point on the server and receive answers as CBA events. They never hold a full copy of the database.

## Tables & Record Schemas

### `persons` Table

| Field | Type | Content |
| --- | --- | --- |
| `id` | String | Record ID |
| `firstName`, `lastName`, `fullName` | String | Name |
| `isPlayer`, `uid` | Bool, String | Player data |
| `face`, `speaker`, `netId` | String | Link to the unit |
| `personRole`, `isPolice`, `isDispatcher`, `isEMS` | String, Bool | Roles |
| `isWanted`, `wantedReason` | Bool, String | Warrant. The reason can be a stringtable key |
| `isImprisoned`, `sentence` | Bool, String | Prison |
| `drivingLicense`, `gunLicense` | Bool | Licenses |
| `criminalRecord` | Array of HashMaps | `title`, `severity`, `date`, `notes` |
| `vehicles` | Array | Plates |
| `notes` | String | Notes of officers |

### `vehicles` Table

| Field | Type | Content |
| --- | --- | --- |
| `vehicleId` | String | Record ID |
| `plate` | String | Unique plate |
| `ownerId`, `ownerName` | String | Owner |
| `className`, `displayName` | String | Vehicle |
| `vehicleType`, `isPolice`, `isEMS` | String, Bool | Service type |
| `isWanted`, `wantedReason` | Bool, String | Wanted status |
| `notes`, `netId` | String | Notes and link to the vehicle |
| `isTowed`, `towReason`, `towedBy`, `towedAt` | Bool, String | Towing. The reason can be a stringtable key |

## Client & Server Functions

All functions use the prefix `kolmip_database_fnc_`. The callback of a client function receives `[result, customArgs, success]`. A request without an answer fails after 15 seconds.

| Client function | Purpose |
| --- | --- |
| `query`, `searchPersons`, `searchVehicles` | Search. The result is `[records, hasMore]` |
| `getRecord`, `getPerson`, `getPersonByUnit` | Read one full record |
| `patchRecord` | Change the allowed fields of a record |
| `addCrime`, `setWantedStatus` | Add a charge or change a warrant |
| `registerUnit`, `registerVehicle` | Get the record of a person or vehicle and create it when allowed |

Officers can change only `notes`, `drivingLicense`, `gunLicense`, `isWanted` and `wantedReason` of a person, and `notes`, `isWanted` and `wantedReason` of a vehicle.

| Server function | Purpose |
| --- | --- |
| `getRecordServer`, `findRecordIdServer`, `queryServer` | Read and search. Indexed fields do not scan the table |
| `patchRecordServer`, `setRecordServer`, `deleteRecordServer` | Change data and update the indexes |
| `registerEncounterServer`, `registerVehicleServer` | Create records |
| `addCrimeServer` | Add a charge |

Players with an open tablet receive the event `kolmip_database_recordsChanged`. The server also raises the local event `kolmip_database_recordChangedServer`.

```sqf
["P_1001", true, "Armed robbery"] call kolmip_database_fnc_setWantedStatus;
```
