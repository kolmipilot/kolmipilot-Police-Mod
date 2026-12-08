# Controls & CBA Settings

## Default Keybindings

Keybindings can be customized under **Options → Controls → Configure Addons → kolmipilot's Police Mod**.

| Action | Default Keybind | Addon | Notes |
| --- | --- | --- | --- |
| Open Police Tablet | `Ctrl + T` | `tablet` | Requires authorization and tablet item |
| Stop Nearest Target | `Shift + Ctrl + S` | `interactions` | Stops nearest civilian or occupied vehicle in front |
| Open Radial Equipment Menu | `Shift + Ctrl + E` | `equipment` | Quick-swap primary/secondary weapons |
| Deploy Spike Strip | `Ctrl + K` | `spikes` | Requires `kolmip_spikes_spikeStrip` in inventory |

<!-- TODO: Verify human-readable localized keybind names from stringtable.xml and document alternative ACE / scroll-menu access paths. -->

## CBA Settings

### Database (`kolmip_database`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_database_debug` | Checkbox | `false` | <!-- TODO: Document RPT debug logging --> |
| `kolmip_database_maxSearchResults` | Slider (`5–200`) | `50` | <!-- TODO: Document search result cap --> |
| `kolmip_database_requirePoliceAuth` | Checkbox | `true` | <!-- TODO: Document police authorization enforcement --> |
| `kolmip_database_enableEncounterRegistration` | Checkbox | `true` | <!-- TODO: Document dynamic encounter registration --> |

### Tablet (`kolmip_tablet`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_tablet_soundEffects` | Checkbox | `true` | <!-- TODO: Document tablet UI sound effects --> |
| `kolmip_tablet_sharePoliceIncidents` | Checkbox | `true` | <!-- TODO: Document sharing police-initiated incidents --> |

### Interactions (`kolmip_interactions`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_interactions_maxStopDistanceOnFoot` | Slider (`5–100`) | `20` | <!-- TODO: Document max stop distance on foot (m) --> |
| `kolmip_interactions_maxStopDistanceInVehicle` | Slider (`10–300`) | `100` | <!-- TODO: Document max stop distance from vehicle (m) --> |
| `kolmip_interactions_hideWeaponOnDismount` | Checkbox | `true` | <!-- TODO: Document weapon holstering behavior on dismount --> |

### Spike Strips (`kolmip_spikes`)

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `kolmip_spikes_enableSpikes` | Checkbox | `true` | <!-- TODO: Document global enable/disable toggle --> |
| `kolmip_spikes_reusableAfterHit` | Checkbox | `true` | <!-- TODO: Document reusability after puncturing tires --> |
| `kolmip_spikes_punctureAllWheels` | Checkbox | `true` | <!-- TODO: Document all-wheel vs contact-wheel behavior --> |
