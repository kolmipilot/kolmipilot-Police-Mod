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
| `vehiclespawner` | Eden vehicle spawner module & terminal scroll actions |
| `civilianspawner` | Eden ambient civilian & vehicle route spawner |
| `carcompat` | Optional Ivory Car Pack compatibility (`ivory_data`) |
| `emcompat` | Optional Expansion Mod Police compatibility (`Expansion_Mod_Police`) |

<!-- TODO: Add an architecture/data-flow diagram (Mermaid or image) illustrating client ↔ CBA events ↔ server database. -->
