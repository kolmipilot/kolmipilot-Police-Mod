# Controls & CBA Settings

## Default Keybindings

Keybindings can be customized under **Options → Controls → Configure Addons → kolmipilot's Police Mod**.

| Action | Default Keybind | Addon | Notes |
| --- | --- | --- | --- |
| Open Police Tablet | `Ctrl + T` | `tablet` | Requires authorization and tablet item |
| Stop Nearest Target | `Shift + Ctrl + S` | `interactions` | Stops nearest civilian or occupied vehicle in front |
| Open Radial Equipment Menu | `Shift + Ctrl + E` | `equipment` | Quick-swap primary/secondary weapons |
| Deploy Spike Strip | `Ctrl + K` | `spikes` | Requires `kolmip_spikes_spikeStrip` in inventory |

The tablet and the spike strip also have ACE self-interactions and scroll-menu actions. Stopping a target has a scroll-menu action.

## CBA Settings

### Database (`kolmip_database`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_database_debug` | Checkbox | `false` | Writes database operations, request counts, reply sizes and query times to the RPT file |
| `kolmip_database_maxSearchResults` | Slider (`5–200`) | `50` | Highest number of records in one search answer. The tablet loads more on demand |
| `kolmip_database_requirePoliceAuth` | Checkbox | `true` | Only police, dispatchers and EMS can use database requests |
| `kolmip_database_enableEncounterRegistration` | Checkbox | `true` | An ID or vehicle check creates a record when the person or vehicle has none |

### Tablet (`kolmip_tablet`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_tablet_soundEffects` | Checkbox | `true` | Plays tablet interface sounds |
| `kolmip_tablet_sharePoliceIncidents` | Checkbox | `true` | Shows incidents created by police or by the generator to all police officers |

### Interactions (`kolmip_interactions`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_interactions_maxStopDistanceOnFoot` | Slider (`5–100`) | `20` | Maximum stop distance on foot in meters |
| `kolmip_interactions_maxStopDistanceInVehicle` | Slider (`10–300`) | `100` | Maximum stop distance from a patrol vehicle in meters |
| `kolmip_interactions_hideWeaponOnDismount` | Checkbox | `true` | Hides the weapon when leaving a vehicle |

### Spike Strips (`kolmip_spikes`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_spikes_enableSpikes` | Checkbox | `true` | Turns spike strips on or off |
| `kolmip_spikes_reusableAfterHit` | Checkbox | `true` | Keeps the strip active after a hit |
| `kolmip_spikes_punctureAllWheels` | Checkbox | `false` | Punctures all wheels. When off, only the wheels that touch the strip are punctured |
| `kolmip_spikes_tyreResistChance` | Slider (`0-100`) | `10` | Chance in percent that a tire is not punctured. Half of these tires are partly damaged |

### Towing (`kolmip_towing`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_towing_enabled` | Checkbox | `true` | Allows police officers to have empty vehicles and wrecks towed |
| `kolmip_towing_delay` | Slider (`0-300`) | `30` | Seconds between the report and the removal of the vehicle |

### Dynamic Interventions (`kolmip_missions`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_missions_enabled` | Checkbox | `true` | Turns the intervention generator on or off |
| `kolmip_missions_maxActive` | Slider (`1-10`) | `2` | Highest number of interventions at the same time |
| `kolmip_missions_spawnInterval` | Slider (`15-600`) | `60` | Seconds between spawn attempts |
| `kolmip_missions_minPlayerDistance` | Slider (`0-1000`) | `150` | Minimum distance in meters between a player and a new intervention |
| `kolmip_missions_autoDispatchMode` | List | Automatic without a dispatcher | Automatic without a dispatcher, always the nearest patrol, or manual only |
| `kolmip_missions_excludeBusyPatrols` | Checkbox | `true` | Skips officers who already have an open incident |
| `kolmip_missions_cleanupDelay` | Slider (`0-900`) | `120` | Seconds before a finished intervention is removed |
| `kolmip_missions_unclaimedTimeout` | Slider (`0-7200`) | `1800` | Seconds before an untouched incident is closed. `0` disables it |
| `kolmip_missions_arrivalDistance` | Slider (`20-150`) | `50` | Distance in meters at which suspects react to the police |
| `kolmip_missions_enableDefault_<id>` | Checkbox | `true` | Allows one built-in intervention |
| `kolmip_missions_debug` | Checkbox | `false` | Writes generator events to the RPT file |

### Dialogue (`kolmip_dialogue`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_dialogue_showOverheadText` | Checkbox | `true` | Shows what nearby people say above their heads |
| `kolmip_dialogue_escapeChance` | Slider (`0-3`) | `1` | Multiplier for the chance that a guilty person runs or attacks during a conversation |
| `kolmip_dialogue_enableTrust` | Checkbox | `true` | The behaviour of the police changes how people cooperate |
