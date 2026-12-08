# Eden 3DEN Attributes

Per-object attributes are available under the **Police Mod** attribute category (`kolmip_attributes`) in the Eden Editor.

## Unit Attributes (`objectBrain`)

| Attribute | Property | Values | Notes |
| --- | --- | --- | --- |
| Police Status | `kolmip_isPolice` | `BOOL` | Authorizes unit as Police and links assigned/synced car |
| Dispatcher Status | `kolmip_isDispatcher` | `BOOL` | Grants Dispatcher creation/assignment access |
| EMS Status | `kolmip_isEMS` | `BOOL` | Grants EMS Dispatch access |
| Person Status | `kolmip_personStatus` | `Not Configured` (0), `Innocent` (1), `Wanted` (2), `Police` (3), `EMS` (4) | <!-- TODO: Detail registration rules --> |
| Danger Level | `kolmip_dangerLevel` | `Automatic` (-1), `0–10` | Overrides encounter danger distribution for AI |
| Warrant Reason | `kolmip_wantedReason` | `STRING` | Optional initial warrant reason |

## Vehicle Attributes (`objectVehicle`)

| Attribute | Property | Values | Notes |
| --- | --- | --- | --- |
| Vehicle Type | `kolmip_vehicleType` | `Civilian` (0), `Police`, `EMS` | <!-- TODO: Document vehicle type registration behavior --> |
