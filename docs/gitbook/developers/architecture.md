# Architecture Overview

**kolmipilot's Police Mod** (`kolmip`) is split into modular addons under `addons/`:

| Addon | Responsibility |
| --- | --- |
| `main` | Shared macros (`script_macros.hpp`, `script_mod.hpp`), version, base settings |
| `common` | Shared role helpers (`isPolice`, `setPolice`, `isEMS`, `setEMS`) |
| `database` | Server-side `missionNamespace` tables (`persons`, `vehicles`), CRUD/search API, CBA transport |
| `tablet` | Tablet item, UI dialog, Dispatch & Incident management, Eden/Zeus modules, ACE vehicle plate checks |
| `interactions` | Encounter actions, stopping/releasing, arrest/surrender, civilian danger profiles & reactions |
| `equipment` | Radial quick-selection weapon menu |
| `spikes` | Deployable spike strips & tire puncturing |
| `towing` | Towing of vehicles with a reason, police car park |
| `vehiclespawner` | Eden vehicle spawner module & terminal scroll actions |
| `civilianspawner` | Eden ambient civilian & vehicle route spawner |
| `missions` | Intervention generator, spawn points, custom missions and automatic dispatch |
| `dialogue` | Conversation sessions on the server and the dialogue window |
| `carcompat` | Optional Ivory Car Pack compatibility (`ivory_data`) |
| `emcompat` | Optional Expansion Mod Police compatibility (`Expansion_Mod_Police`) |

## Data Flow

```mermaid
flowchart LR
    Client -- "sendServerRequest (remoteExecCall)" --> Entry[receiveServerRequest]
    Entry -- "real sender ID" --> Handler[Registered handler]
    Handler --> Tables[(Server tables and indexes)]
    Handler -- "owner event with the answer" --> Client
    Tables -- "batched recordsChanged" --> Subscribers[Players with an open tablet]
```

Each server handler is registered with `kolmip_common_fnc_addRequestHandler`. It receives the sender's owner ID from the engine as the first argument and has to call `kolmip_common_fnc_isValidSender` for the unit in the request.
