# Tasks & Development Progress

## Radial equipment menu, new look (implemented 2026-12-31, not tested in-game)

- [x] Round wheel with one segment for each carried weapon (up to 8), own weapon icons, highlight and weapon preview in the middle (`addons/equipment/data`, generated textures).
- [ ] Run `tests/run-tests.bat -Sections "equipment"` and check the look on 16:9 and other screen ratios.

## Dialogue without the police record (implemented 2026-12-31)

- [x] The window shows only the name and number from the ID. Radio check and tablet are opened from the conversation, which then continues in the same place.
- [ ] Check it in multiplayer with two officers.

## Stage 3 (implemented 2026-12-28, tested automatically once)

- [x] New spike strip model with four visual LODs and a `camo` selection. The geometry of the old model was kept.
- [x] Wheels are hit when they cross the strip, with a 10% chance that a tire resists or is only partly damaged.
- [x] `towing` addon: ACE action with a reason, database entry, police car park module, release.
- [x] Dialogue: public trust, warnings, tickets, apologies, witness questions.
- [x] Automated tests prepared in `tests` (mission, runner, report with screenshots).
- [x] First run of `tests/run-tests.bat -Mode all` on 2026-12-28: single player 101 passed and 15 failed, local server 100 passed and 16 failed. The causes were fixed in the mod (tablet tabs, plates, layout) and in the test (dialogue clicks).
- [x] Second run with the fixes: single player 107 passed and 1 failed, local server 116 passed and 0 failed.
- [x] Third run: single player 118 passed and 1 failed, local server 122 passed and 1 failed, no script errors. The failed check was a mistake of the test (deleted vehicles blocked the road).
- [x] Fourth run (`tablet` and `missions`, single player): 75 passed, 0 failed, no script errors.
- [ ] Check by hand: two players at the same time, module windows in Eden and Zeus, look of punctured wheels, play with other mods.

## Stage 2 (implemented 2026-12-28, not tested in-game)

Approved and implemented: database and network rework, performance fixes, all six interventions with their lifecycle, Mission Director and Custom Mission modules, and the graphical dialogue window. Checked with `hemtt check` (0 errors) and the stringtable validator. No part of this stage has been run in Arma 3 yet.

### Test in-game first

- [ ] Dedicated server with two police clients: search, open and edit one record at the same time; compare request and reply sizes in the RPT with `kolmip_database_debug` enabled.
- [ ] Respawn, JIP and reconnect of a police player: role, tablet and dispatch still work.
- [ ] Each intervention from report to cleanup, with and without a dispatcher; more than `maxActive` interventions one after another.
- [ ] Mission Director with a trigger; one custom mission with a crewed vehicle, props, waypoints and `OnSpawnCode`, spawned twice.
- [ ] Dialogue on foot and with a vehicle crew: refusal, search, escape, attack, arrest, release, two officers on one person, window layout on different UI scales.
- [ ] Spike strips: player and AI drivers, local and remote vehicles, `reusableAfterHit` and `punctureAllWheels` on and off.
- [ ] Melee AI with the lower update rate.

### Still open

- [ ] `kolczatki.p3d`: the Geometry LOD has no mass.
- [ ] Headless client ownership of generated units.
- [ ] Overhead replies through CQB Interactions. The dialogue addon draws its own text; the CQB API was not verified.
- [ ] GitBook: screenshots, release notes for 0.3.0 and 0.4.0, Workshop and server installation, optional mods.

---

## Phase 1 — Spike Strips (`spikes` component)

- [x] **Create `spikes` addon structure**
  - [x] Follow `extras/blank` template with `$PBOPREFIX$`, `script_component.hpp`, `CfgEventHandlers.hpp`, `config.cpp`
  - [x] Create `addons/spikes/data/` folder for assets (`kolczatki.p3d`, `tekstura_black_co.png`, `tekstura_black.rvmat`)
  - [x] Add English and Polish localizations in `stringtable.xml`
- [x] **Configure spike strip classes**
  - [x] Inventory item `kolmip_spikes_spikeStrip` in `CfgWeapons` (`ItemCore` / `CBA_MiscItem_ItemInfo`)
  - [x] Ground weapon holder `kolmip_spikes_spikeStripItem` in `CfgVehicles` (`Item_Base_F`)
  - [x] Deployed world object `kolmip_spikes_spikeStripDeployed` in `CfgVehicles` (`ThingX`) referencing `kolczatki.p3d` and materials
- [x] **Deployment mechanisms**
  - [x] ACE self-interaction under `["ACE_SelfActions", "ACE_Equipment"]`
  - [x] Persistent scroll action menu via `CBA_fnc_addPlayerAction`
  - [x] Configurable CBA keybinding (default: `Ctrl + K`) under mod controls
- [x] **Retrieval / Pickup mechanisms**
  - [x] ACE interaction on deployed spike strip (`["ACE_MainActions"]`)
  - [x] Scroll action menu on deployed spike strip
  - [x] Safe inventory return / ground drop fallback and server cleanup
- [x] **Vehicle detection & Wheel puncturing**
  - [x] Server-authoritative monitoring PFH for vehicle collision detection
  - [x] Zero-latency local client driver PFH for instant puncture reaction
  - [x] Universal wheel hitpoint detection across vanilla and modded vehicles via `getAllHitPointsDamage`
- [x] **CBA Settings**
  - [x] `kolmip_spikes_enableSpikes` (Enable/disable system)
  - [x] `kolmip_spikes_reusableAfterHit` (Configurable reusability after hit)
  - [x] `kolmip_spikes_punctureAllWheels` (All wheels vs front/random wheels)
- [x] **Asset verification & In-game testing**
  - [x] Place `kolczatki.p3d`, `tekstura_black_co.paa`, and `tekstura_black.rvmat` into `addons/spikes/data/` (user asset step)
  - [x] Verify in-game visual model placement and wheel popping in dedicated MP environment
- [x] **fixes**
  - [x] change `tekstura_black_co.png` to `tekstura_black_co.paa` in config definitions
  - [x] fix stringtables to use `<Project name="KOLMIP">` and standard `STR_KOLMIP_{Component}_{Key}` IDs (passes `python tools/stringtable_validator.py`)
  - [x] remove duplicate ACE action from `CfgVehicles.hpp` so retrieve spike strip action appears only once in ACE interaction menu

---

## Phase 1 - fix
 - [x] only wheel on spike should brake, rest stay ok, of course when all wheels are on spikes destroy all

---

## Phase 2 — Secondary Weapon Selection

- [x] Design a radial or other intuitive quick-selection menu for the sidearm, taser, and police baton, without opening the inventory.
- [x] Support equipment stored in the player's backpack and prevent unintended item or weapon loss during switching.
- [ ] Maintain multiplayer compatibility and compatibility with other weapon-related mods where reasonably possible.

---

## Phase 3 — Police Database and Tablet

- [x] Create new addon named database, it will work as backend. backend working on server. database should be table or few tables connected in the future, i think in mission namespace. to prevent lags on network traffic, database should be only in full form on server, and clients should have acces to eventhandlers to search, add delete. you know like in mysql with php.
  - [x] Created `database` component using `$PBOPREFIX$`, `script_component.hpp`, `CfgEventHandlers.hpp`, `config.cpp`, `stringtable.xml`
  - [x] Initialized server-side database storage in `missionNamespace` (`GVAR(tables)`) with modular table support (`persons`, `vehicles`)
  - [x] Server-authoritative CRUD functions (`fnc_createTableServer`, `fnc_getTableServer`, `fnc_setRecordServer`, `fnc_getRecordServer`, `fnc_deleteRecordServer`, `fnc_queryServer`)
  - [x] CBA Settings (`QGVAR(debug)` for RPT logging, `QGVAR(maxSearchResults)` slider)
- [x] Define database structure and networking architecture
  - [x] Server event handlers for remote queries (`QGVAR(queryServer)`), gets (`QGVAR(getRecordServer)`), saves (`QGVAR(saveRecordServer)`), and deletes (`QGVAR(deleteRecordServer)`)
  - [x] Client asynchronous request tracking (`fnc_sendRequest`, `fnc_handleResponse`) with client response events via `CBA_fnc_targetEvent`
  - [x] Client-facing async API functions (`fnc_query`, `fnc_getRecord`, `fnc_saveRecord`, `fnc_deleteRecord`) with immediate fallback for local server/SP execution
  - [x] Global notification event `QGVAR(recordChanged)` on record insertion/update/deletion
- [x] Implement person registry structure
  - [x] Standard person record schema (`id`, `firstName`, `lastName`, `fullName`, `isPlayer`, `uid`, `face`, `speaker`, `isPolice`, `isWanted`, `wantedReason`, `drivingLicense`, `gunLicense`, `criminalRecord`, `vehicles`, `notes`, `netId`)
  - [x] Extract identity and populate records from in-game units (`fnc_createPersonData`, `fnc_createPersonFromUnit`)
  - [x] On-demand unit registration (`fnc_registerUnit`) with global unit tracking variable (`QGVAR(personId)`)
  - [x] Query, search, and update functions (`fnc_getPerson`, `fnc_getPersonByUnit`, `fnc_searchPersons`, `fnc_savePerson`, `fnc_deletePerson`, `fnc_addCrime`, `fnc_setWantedStatus`)

### Police Tablet UI

- [x] Create a separate `tablet` addon for the police tablet item and its user interface; keep database storage and operations in the `database` addon.
- [x] Restrict tablet functionality and database requests/updates to server-authorized police officers; the server reads the sender from `remoteExecutedOwner` through one entry point in `common`.
- [x] Add a person search and record view using the existing asynchronous database API; request and synchronize only the data needed by the UI.
- [x] Provide a wanted-persons view and allow officers to search by available identity information.
- [x] Allow authorized officers to add and edit roleplay information, notes, license status, wanted status, and criminal or violation history for already registered persons.
- [x] Provide clear loading, empty, and error states for asynchronous searches and saves.
- [ ] Verify tablet access, search, and person-record updates in single-player and dedicated multiplayer, including authorized clients joining mid-mission without receiving the full database.

Do not automatically register unconfigured units in this phase. Tablet edits apply to existing person records; mission-maker registration and encounter-based registration are handled in later phases.

### Tablet v2

- [x] Add an Eden Editor unit checkbox for police status; the server maintains the authorization list.
- [x] Point the inventory and ACE action icons to `addons/tablet/data/tablet_icon_ca.paa`.
- [x] Add the custom icon asset at `addons/tablet/data/tablet_icon_ca.paa` (user-provided PAA).
- [x] Fix the reported tablet UI callback parsing errors and missing control configuration fields from the Arma RPT. The diagnostic excerpt below is retained as historical context.
- [ ] Make sure everthing will work in multiplayer therotical code check
- [ ] Make sure evertyhing works in multiplaeyr dedicated server in practice

## Phase 4 — Vehicle Database and Manual Registration

Implemented explicit, server-side vehicle registration on the existing database backend. Vehicle records are stored in memory for the mission; no automatic registration or generated plates are included.

- [x] Define vehicle records with a unique internal vehicle identifier, registration plate, owner link to a person record, vehicle type/class, registration and wanted status/reason, and relevant notes.
- [x] Implement vehicle create, search, read, update, and delete through the existing database API and server handlers.
- [x] Add an Eden/Zeus module to register synchronized vehicles and assign or edit their plate, optional existing-person owner, wanted status/reason, and notes.
- [x] Allow a synchronized AI/person object to be registered and assigned as vehicle owner without manually entering a UID.
- [x] Validate plate format and uniqueness server-side, validate owner links, and keep a person's owned-vehicle list consistent when vehicle ownership, plates, or records change.
- [x] Ensure module registration runs server-side and does not automatically register every vehicle in the mission.
- [x] Add vehicle search and record views to the tablet, including lookup by plate, owner, vehicle details, and wanted/registration status.
- [ ] Verify manual registration, plate uniqueness/validation, owner links, tablet lookup, and multiplayer synchronization.

This phase provides manual, mission-maker-assigned plates and vehicle records. Automatic plate generation and encounter-based vehicle registration belong to the dynamic interaction phase.

### Mission Vehicle Spawner

- [x] Add a parameterless Eden/Zeus module in the shared Police Mod category that treats synchronized `Car` vehicles as hidden spawn templates and all other synchronized objects as vanilla scroll-menu terminals.
- [x] Spawn selected vehicle copies at the module position, copying vehicle cargo and appearance customization.
- [x] Delete the last spawned vehicle before spawning another if it remains within 2 m of the module.
- [x] Register spawned police vehicles in the database and link them to the police officer who spawned them.
- [ ] Verify shared Eden category, high-priority terminal action grouping, template hiding, 2 m vehicle replacement without spawn collisions, database registration/ownership, spawned cargo/appearance, and multiplayer/dedicated-server JIP behavior in-game.

## Phase 5 — Minimal Eden/Zeus Person Configuration

This phase added the innocent/wanted registration choice. The optional Eden danger-level attribute and its encounter behavior are tracked in Phase 8.

- [x] Add Eden and Zeus options to leave a person unconfigured or explicitly register them as innocent or wanted.
- [x] Apply configuration server-side to AI and player units and expose registered records to the tablet and vehicle-owner lookup.
- [x] Keep the Wanted tab limited to records explicitly marked wanted; innocent records remain outside that list.
- [x] Keep unconfigured units out of the database; no civilian behavior effects or automatic registration are implemented.
- [x] Fix the wanted-status modal layout so the toggle, reason field, and action buttons do not overlap.
- [x] Add an optional warrant-reason field to the Eden person attribute and Zeus person module.
- [x] Add 3DEN module `moduleRegisterPerson` and extend `moduleConfigurePerson` to register players and units as police, EMS, wanted criminals, or innocent civilians in the database.
- [x] Update 3DEN `is police` attribute to register player/unit as police officer in the tablet and automatically register their assigned or synchronized car as a police car.
- [x] Add option in `moduleRegisterVehicle` and 3DEN vehicle attributes to register vehicles as police or EMS vehicles in the database.
- [x] Restrict danger level, automatic escape, and police encounter interactions so they do not affect human players.
- [x] Add an ACE self-interaction category for player-controlled units to show identity, valid driving/weapon licenses, the EMS license, or police badge to nearby players; keep AI-targeted document checks unavailable for player-controlled units.
- [ ] Verify player document actions, role/license gating, and nearby-player presentation in single-player and dedicated multiplayer.
- [x] Verify module placement/configuration in Eden and runtime behavior through Zeus in multiplayer.
- [x] Fix overlaping windows, change warranty, add wyrok (sentence field in the prison window)

## Phase 6 — Dynamic Police Interactions and Encounter-Based Records, Simple Implementation

- [x] Add ACE person interactions for ID, driving-license, and purpose checks; display responses and record results with ACE structured text.
- [x] Register a person on explicit interaction only when encounter registration is enabled; retrieve existing records for registered units.
- [x] Add ACE vehicle interactions for plate checks and display results with ACE structured text.
- [x] Register checked vehicles only when encounter registration is enabled and link the current driver as owner when available.
- [x] Generate a unique plate for dynamically registered vehicles while preserving existing/manual/Ivory plates.
- [x] Keep encounter requests authorized and validate stop and wanted-AI actions on the server before dispatching actions to the AI's local machine.
- [x] Add a configurable keybind and scroll-menu action to stop the nearest person or vehicle in front; play `gestureFreeze` when the officer is on foot.
- [x] Register the stopped person, or the vehicle and its driver, during the takedown when encounter registration is enabled.
- [x] Add ACE interactions to release a stopped person or vehicle.
- [x] Add a simple wanted-AI reaction: ignore the officer, flee, or change to OPFOR and attack when armed.
- [x] In Eden and multiplayer, verify the vanilla `addAction` takedown entry appears in the scroll menu on foot and from a patrol vehicle, and follows the player when entering, exiting, or respawning.
- [x] Test the maximum takedown distance settings: defaults are 20 m on foot and 100 m from a patrol vehicle; confirm targets inside the configured distance can be selected and targets beyond it cannot.
- [x] Verify takedown selects only people on foot or occupied vehicles with a person driving, never animals, empty vehicles, or vehicles with no person driver.
- [x] Verify takedown silently registers an encountered person and, for occupied vehicles, a plate and driver owner when encounter registration is enabled; confirm officers can then use ACE interactions/tablet checks and release a stopped person or vehicle.
- [x] Verify the keybind still works and that takedown itself displays no identity, plate, or stop-target information.
- [x] Verify wanted-AI reactions and Ivory/manual/generated plate behavior in Eden and multiplayer runtime tests.

## Phase 7 - radial equipment menu

- [x] Create ui / gui radial menu element
- [x] Wait for my acceptaion
- [x] Dynamically load carried primary and secondary weapons into the radial menu.
- [x] Add a configurable CBA keybind to open the radial menu
- [x] Wait for accept
- [x] Swap the equipped handgun or primary weapon with a selected carried weapon while preserving weapon state.
- [x] Verify primary weapon switching and state preservation in-game.
- [x] Final acceptation
- [x] Replace radial-menu text labels with equipment icons

## Phase 8 - Dynamicaly advanced civilian innocent / wanted interaction system

### Phase 1 - Move already existing base functions, and create new base fucntion into interactions addon.

- [x] Wbk mele remoteExec and spawn to scheduler, if possible, mayaby some fucntions needs to be called scheduled
- [ ] Wbk mele knife attack script
- [x] Move civilian encounter actions, person checks, release actions, and wanted-person reactions from the tablet addon to interactions; keep ACE vehicle plate checks and tablet UI in tablet.
- [x] Route fleeing escalation through the existing pistol or melee attack functions, with a single shared hostile-group setup.
- [x] Generate a server-side civilian danger profile on first stop, give wanted persons a higher danger distribution, and make wanted-aware civilians at danger 7+ flee (with danger 10 retaining its immediate-attack chance) when stopped.
- [x] Add a 3DEN danger-level override (0-10) while retaining automatic wanted-based danger as the default.
- [x] Make danger 0 always surrender when arrested; make danger 10 attack immediately or flee without surrendering, then attack after 10 completed waypoints.
- [x] Add an ACE arrest interaction that uses the shared danger profile to trigger surrender or escape, including exiting a vehicle before surrender.
- [x] Stop and clean up an active escape when ACE or another mod surrenders the civilian.
- [x] Limit ID interaction output to first and last name with an optional record ID; keep wanted status for database checks.
- [x] Limit ACE vehicle plate-check output to the registration plate; officers can search the tablet manually for additional record details.
- [x] Add a danger-level option to the Configure Person module, matching the per-unit Eden danger-level setting.
- [x] Hide the person record while the add-charge or wanted modal is open to prevent overlap.
- [ ] Verify per-unit and Configure Person module danger-level settings, extreme danger behavior, arrest, vehicle dismount/surrender, escape, and ID display in single-player and dedicated multiplayer.

### Phase 2 - Implement DynamicInteractionSystem.md

- [x] Make functions, alghortims and other needed stuff to implement full system specifacted in `DynamicInteractionSystem.md` (`addons/dialogue`)
- [ ] Verify the dialogue system in single-player and on a dedicated server

## Phase 9 - Dispatch and Incident Management

Add a tablet **Dispatch** tab for dispatcher-created reports and police incidents. Use the same incident record and response flow for both sources, while keeping notification behavior distinct.

### Roles and Registration

- [x] Add an `isDispatcher` role option to the 3DEN unit attributes and the Configure Person module.
- [x] Allow a person to be both `isPolice` and `isDispatcher`; dispatchers can create and assign reports, while police units can respond to them.
- [x] Register dispatcher role/status in the person database and present it with a mod-appropriate dispatcher identifier (for example, dispatcher/911 operator); keep all role labels localized.
- [x] Restrict Dispatch-tab creation and assignment controls to authorized dispatchers; allow authorized police to browse and respond to incidents.
- [x] Add an independent `isEMS` role option to Eden unit attributes and the Configure Person module, and synchronize it with person records.
- [x] Allow EMS-only units to open the tablet directly to Dispatch without granting access to police-only person and vehicle tools.

### Incident Records and Dispatch

- [x] Store an incident title, description, map location, status (`Open`, `In Progress`, or `Completed`), responding units, and notes.
- [x] Let dispatchers create reports and assign one or more police units from the database.
- [x] Notify assigned units about a dispatcher-created report. When an assigned unit accepts, create an Arma task for that unit and set it as its active task.
- [x] Let unassigned police see the incident marker and join manually; do not send them an assigned-unit notification or automatically create a task until they join.
- [x] On the first unit accepting or joining an open incident, change its status to `In Progress`; track all responding units as additional units join.
- [x] Let responding police complete an incident by entering a closing reason, adding a note, or both; require at least one of these before completion.
- [x] Keep completed incidents and their notes available for review in the Dispatch tab.
- [x] Let dispatchers assign EMS units from the live role roster; notify assigned EMS and give them access to the incident marker and response action.
- [x] Let dispatchers or a responding police unit request EMS support; notify EMS units and show the incident to them for manual acceptance.
- [x] Let EMS accept a call, receive an active Arma task, appear in the EMS response list, and finish the EMS response without closing the police incident.

### Police-Initiated Incidents, Map, and Networking

- [x] Let police open an unassigned, police-initiated incident using the same fields, statuses, task behavior, and join flow as a dispatcher-created report.
- [x] Add a Zeus module that creates an unassigned incident at its placement location and lets the Zeus enter its title and description; police and dispatch can assign or join units later.
- [x] Do not send a global pop-up notification for police-initiated incidents. Show their map markers to eligible police so other units can join manually.
- [x] Add a server-side CBA setting to control whether police-initiated incidents are shared with other police; default to sharing markers without pop-up notifications so units can assist.
- [x] Distribute incident markers and updates to police units (`isPolice`) rather than requiring every recipient to carry a tablet, unless implementation review finds tablet-based filtering simpler and equally reliable.
- [x] Keep incident state server-authoritative and synchronize only relevant incident changes to eligible police to limit network traffic.
- [x] Add optional links from incident notes to existing person or vehicle database records so officers can reference records without retyping details.
- [x] Add every new tab label, field, status, notification, task title, validation message, and CBA setting to both Polish and English stringtables.
- [ ] Verify dispatcher/police/EMS permissions, EMS requests and notifications, assignment/acceptance, task activation/completion, status transitions, map visibility, and joining-player synchronization in single-player and dedicated multiplayer.

## Prison and Detention

- [x] Add an Eden prison-area module with configurable dimensions and a default 3 x 3 x 2 m destination area.
- [x] Add an authorized tablet action that confirms transfer with the person's complete registered charge list and moves the person to the nearest configured prison area.
- [x] Add a server-side CBA checkbox to delete the transferred person's record or retain it with the officer and time noted.
- [x] Delete transferred AI units after the record update and hide record-editing controls for retained prisoner records.
- [ ] Verify AI and player transfers, record retention/deletion, and server authorization in single-player and dedicated multiplayer.

## Phase 10 - Dynamically Generated Interventions (Dynamic Mission Generator & Auto Dispatch)

> **Design adjustments from the initial concept:**
> - **Eden `Init` field:** Arma 3 executes it once at mission start and **does not allow reading the raw `Init` string in SQF at runtime**. For custom missions, instead of copying `Init`, use a dedicated module attribute (e.g., `OnSpawnCode`) and/or an optional template object variable (e.g., `this setVariable ["kolmip_missions_onSpawn", { ... }]`).
> - **`findNearestPatrol` in `common`:** Instead of `nearestObjects`, iterate exclusively over the existing server-side `kolmip_common_policeUnits` list in `addons/common` and compare distances with `distanceSqr`. This is significantly lighter and reusable across addons.
> - **Dispatch integration (Phase 9):** The current `addons/tablet/functions/fnc_handleDispatchRequestServer.sqf` accepts incident creation only from players (`isPlayer`). The generator must not bypass client validation — it needs a dedicated server-only function in `tablet` creating incidents with `source = "system"`, plus adding `"system"` to the visibility filters in `tablet`.
> - **Location categories:** Use a single fixed list of tags/enums with multi-select (checkboxes) on both spawn points and custom missions instead of free text, avoiding typos and enabling flexible matching (`arrayIntersect`).
> - **Auto-dispatch mode:** Distinguish between having an active dispatcher (`isDispatcher`) and playing without a dispatcher / solo (1 officer) — in solo or when no dispatcher is online, automatically assign the nearest available patrol; when a dispatcher is online, leave the report `Open` (configurable in CBA).

### 1. Architecture and New `missions` Addon (`kolmip_missions`)

- [x] Create the `addons/missions` addon skeleton following project conventions (`$PBOPREFIX$`, `script_component.hpp`, `CfgEventHandlers.hpp`, `CfgVehicles.hpp`, `config.cpp`, `XEH_PREP.hpp`, `XEH_preInit.sqf`, `XEH_postInit.sqf`, `XEH_preStart.sqf`, `stringtable.xml`).
- [x] Configure `CfgPatches` dependencies: `kolmip_main`, `kolmip_common`, `kolmip_database`, `kolmip_tablet` (with optional integration for behaviors and `dangerLevel` from `kolmip_interactions`).
- [x] Design server-side registries and active mission lifecycle (`GVAR(spawnPoints)`, `GVAR(customTemplates)`, `GVAR(defaultMissionDefs)`, `GVAR(activeMissions)`) — fully server-authoritative without scanning the whole map.
- [x] Add a lightweight server-side scheduler (CBA PFH running on an interval, e.g., every few/several seconds) checking the active mission limit, spawn cooldown, online police availability, and free spawn points.

### 2. Nearest Patrol Lookup Function (`addons/common`)

- [x] Add public function `kolmip_common_fnc_findNearestPatrol` (`addons/common/functions/fnc_findNearestPatrol.sqf` + entry in `addons/common/XEH_PREP.hpp`).
- [x] Iterate over the server-side `GVAR(policeUnits)` list (`missionNamespace getVariable [QGVAR(policeUnits), []]`) instead of `nearestObjects`, comparing distances with `distanceSqr`.
- [x] Support optional filter arguments:
  - target position (`_pos`),
  - maximum radius (e.g., `-1` / `0` = unlimited),
  - players only (`_playersOnly`, default `true` for dispatch),
  - excluded units (e.g., officers already assigned to an active incident or off-patrol),
  - option to return either the single closest unit or a sorted list of candidates.
- [x] Skip `isNull` and `!alive` entries (optionally pruning stale entries from `policeUnits` or filtering safely).
- [x] Return `objNull` (or `[]` in list mode) when no eligible police officer is found.

### 3. Location Categories and Spawn Point Module (`moduleMissionSpawnPoint`)

- [x] Define a shared, fixed list of location categories (enum/tags reused by spawn points, default missions, and custom missions):
  - `residential`,
  - `slums`,
  - `luxury`,
  - `public_institution` (hospital / public building),
  - `airport`,
  - `port`,
  - `industrial`,
  - `road` (road / street — for traffic incidents and pursuits).
- [x] Add 3DEN module `moduleMissionSpawnPoint` under the `kolmip` category:
  - multi-select category checkboxes (if none are checked, treat as no match or provide an explicit `AnyLocation` option),
  - optional `RequiresRoad` flag / nearby road check (`nearRoads`) so vehicle incidents do not spawn inside courtyards,
  - use module azimuth (`getDir`) as the base direction for rotating custom mission scenes,
  - optional position jitter radius around the module (for simple default missions),
  - per-point cooldown so the same location does not receive back-to-back incidents,
  - optional district name/description for insertion into the Dispatch report text.
- [x] When picking a spawn point, exclude points that:
  - do not match the selected mission's categories,
  - are currently occupied by an active mission,
  - are on cooldown,
  - are closer to any player than `MinPlayerSpawnDistance`.
- [x] If no matching spawn point is available, skip the attempt safely (log in debug mode) without infinite loops or errors.

### 4. Default Missions (Simple, 1–2 Units / 1 Vehicle)

- [x] Define a shared data structure for default missions: `id`, `categories`, `requiresRoad`, `weight`, `title` (stringtable), `description` (stringtable), `spawnFn`, `cleanupFn`, `autoDispatch` (whether to emit a Dispatch report immediately).
- [x] Provide default class pools (vanilla Arma 3 fallback) with the option to override or extend for modded setups (e.g., custom civilian/vehicle classes via module/CBA or optional template reuse from `civilianspawner`).
- [x] Implement the initial set of simple interventions:
  - [x] **Wanted vehicle (`wanted_vehicle`)** — categories: any / `road` (`requiresRoad = true`); 1 vehicle + 1 driver; automatically register the vehicle in `vehicles` as `isWanted = true` with a wanted reason (and register the driver in `persons` so tablet and ACE plate checks work); road patrol route.
    - [ ] Verify road driving and both database entries in-game.
    - Loadouts / Unit classes: `C_man_1, C_man_p_beggar_F, C_Man_casual_9_F, C_Man_casual_5_v2_F, C_man_polo_4_F, C_man_p_fugitive_F` default loadout, based on charges register dangerous level from 2-6, maybay add some other wanted reasons than those type below, like rape, murder, shooting, assault battery, then register them i think 6-8 mayabye 10 for some.
    - Vehicle classes: `"C_Hatchback_01_F", "C_Hatchback_01_sport_F", "C_Offroad_01_F", "C_SUV_01_F", "C_Van_02_transport_F"`
    - Prompt / what it should look like: `just one random car, with one driver, registered as wanted to database, both wanted river and car, lets say Failure to appear in court, unpaid traffic tickets, skipping jury duty, minor probation violations, unpaid child support, contempt of court, petty theft, disturbing the peace, public intoxication, trespassing. if possile use stringtables so english and polish translations. car should stay still on road shoulder or drive cycle.`
  - [x] **Reckless driving (`reckless_driving`)** — categories: `road` (or any with a nearby road); 1 vehicle + 1 driver; fast, aggressive road waypoint loop (`CARELESS` / `FULL` with stuck/destruction handling); elevated `dangerLevel` profile.
    - Loadouts / Unit classes: `same classes as upper, register some as deangerous level 2,3 some i max max 6 `
    - Vehicle classes: `"C_Hatchback_01_sport_F", "C_SUV_01_F", if ivoery is loaded then also add "ivory_supra", "ivory_rs4", "ivory_e36", "ivory_m3", "ivory_challenger", "ivory_charger", "ivory_lfa", "ivory_evox", "ivory_r34", "ivory_wrx"`
    - Prompt / what it should look like: `fast driving vehicles in large cycles.`
  - [x] **Drug dealing (`drug_dealing`)** — categories: `slums`, `port`, `industrial`, `residential`; 2 civilians (optional parked vehicle / small prop); meeting at a safe foot position with configurable/elevated `dangerLevel` when stopped.
    - Loadouts / Unit classes: `same classes as above, add backpack B_Messenger_Black_F with random amount of 'kolmip_props_bag_weed, kolmip_props_bag_powder, kolmip_props_brick_3, kolmip_props_roll_1, kolmip_props_roll_3, kolmip_props_roll_6, kolmip_props_brick_1' remember that they are small mans so dont give them all columbian export`
    - Vehicle classes: `chose from vehciels fom above`
    - Prompt / what it should look like: `2 civilians (optional parked vehicle / small prop); meeting at a safe foot position with configurable/elevated `dangerLevel` when stopped`
  - [x] **Disturbance / argument (`disturbance`)** — categories: `public_institution`, `residential`, `airport`, `port`; 1–2 units at a safe foot position; simple encounter that may escalate or surrender.
    - Loadouts / Unit classes: `choose some from above`
    - Vehicle classes: `no vehicles for now`
    - Prompt / what it should look like: `two people yelling togethier. add some custom dialog system with ice inteations what happend etc. invnet some scenarios i think 3/4 are fine. `
  - [x] **Theft / suspicious activity (`theft`)** — categories: `luxury`, `residential`, `airport`, `port`; 1–2 units (optional nearby vehicle); register suspect/vehicle per database rules
    - Loadouts / Unit classes: `<!-- paste here -->`
    - Vehicle classes: `<!-- paste here -->`
    - Prompt / what it should look like: `<!-- paste here -->`
  - [x] **Gang shooting (`gang_shooting`)** — categories: `slums`, `port`, `industrial`; small firefight between 2 sides (1–2 per side for performance and easy placement); independently toggleable in CBA.
    - Loadouts / Unit classes: `choose random classes from above, change thier sides to opfor/indfor add them pistols and ammo, look for classes from intearactions escape exit with shooting. give them two three mags`
    - Vehicle classes: `choose some from above, maybe add ivory_challenger`
    - Prompt / what it should look like: `opfor and indfor fighting, disable damage and AI PATH, enable when polcie show up in 20/50M? `
- [x] Ensure default missions never spawn inside buildings or obstacles (foot units: safe position / `findSafePos` or exact spawn point; vehicles: `nearRoads` + collision/bounding-box check).

### 5. Custom Missions (`moduleCustomMission`)

- [x] Add 3DEN module `moduleCustomMission` under the `kolmip` category:
  - Dispatch report title and description (with stringtable fallback),
  - multi-select location categories (same tags as `moduleMissionSpawnPoint`),
  - selection weight (`Weight`) and optional per-mission cooldown,
  - optional `AutoDispatch` flag (whether to emit a Dispatch report immediately on spawn),
  - optional `OnSpawnCode` field (executed server-side only after all entities spawn, receiving `[_missionId, _spawnPos, _spawnDir, _units, _vehicles, _props, _groups]`),
  - optional `RequiresRoad` flag and minimum clear radius.
- [x] On server module initialization (after mission start), capture a full snapshot of synchronized entities and **delete the original template entities** (consistent with `civilianspawner` / `vehiclespawner`).
- [x] Archive and recreate templates at the chosen spawn point (converting position offsets and rotating relative to the spawn point's `getDir`):
  - **Units (`CAManBase`):** class, `side`, `getUnitLoadout`, identity (face/voice/name if set), skill/stance, relative position and direction, group membership, and vehicle role (`assignedVehicleRole` + template vehicle index).
  - **Vehicles (`LandVehicle` / other vehicles):** class, `BIS_fnc_getVehicleCustomization`, cargo (`getWeaponCargo`, `getMagazineCargo`, `getItemCargo`, `getBackpackCargo`), fuel/lock state (`locked`)/damage, relative position and direction, crew seating after spawn.
  - **Objects/assets (props):** class, relative position and direction, optional terrain alignment (`setVectorUp surfaceNormal` / ATL height).
  - **Group waypoints:** for each synchronized group, read `waypoints _group` and copy type, offset position relative to the module, `behaviour`, `combatMode`, `speedMode`, `formation`, `completionRadius`, `timeout`, `statements` (`waypointStatements`), and `script`.
  - **Police Mod configuration:** carry over safe config parameters (`wanted`, `wantedReason`, `dangerLevel`, `vehicleType`, custom plate if provided) and **register fresh records in `database` on each spawn** — **do not copy raw `personId` / `vehicleId`** to avoid DB collisions when the same template spawns again.
  - **Custom code instead of Eden `Init`:** support an optional template object variable (e.g., `kolmip_missions_onSpawn`) and module `OnSpawnCode` (executed server-side after spawn); document in the module description that the standard Eden `Init` field is not copied automatically by Arma 3.
- [x] Harden custom scene spawning: delete empty template groups, avoid `createVehicle` collisions, and tag all spawned objects/groups with `missionId` for cleanup.

### 6. Auto Dispatch and Director Module (`moduleMissionDirector` / `moduleAutoDispatch`)

- [x] Add a dedicated server-only function in `addons/tablet` that saves an incident to the `incidents` table with `source = "system"`, `missionId` and `missionType`, and triggers the existing dispatch sync flow.
- [x] Extend the police visibility filter `_source in ["dispatcher", "zeus"]` to include `"system"` in:
  - [x] `addons/tablet/functions/fnc_handleDispatchRequestServer.sqf` (`join`),
  - [x] `addons/tablet/functions/fnc_updateDispatchIncidentServer.sqf`,
  - [x] `addons/tablet/functions/fnc_syncDispatchServer.sqf`.
- [x] Add automatic patrol assignment when creating a system incident:
  - `AutoWhenNoDispatcher`: if no active player holds `isDispatcher` (or only 1 police player is online), call `kolmip_common_fnc_findNearestPatrol`, write the result to `assignedUnits`, and send `dispatchNotification` (type `"assigned"`) to that patrol; if a dispatcher is online, leave the incident `Open` for manual assignment,
  - `AlwaysNearest`: always assign the nearest available patrol via `findNearestPatrol`,
  - `ManualOnly`: create an unassigned `Open` incident (visible on map and in tablet) without auto-assignment.
- [x] Add a lightweight 3DEN module `moduleAutoDispatch` / `moduleMissionDirector` (`kolmip` category, optionally trigger-activated via `isTriggerActivated = 1`) letting mission makers enable/disable the system per mission, override the auto-dispatch mode, and optionally override scenario defaults.
- [x] Tie incident completion (`Completed` in tablet) to active mission lifecycle:
  - trigger safe entity cleanup after completion (e.g., once players leave a configured radius or after a short delay, so bodies/vehicles do not vanish in front of officers),
  - also handle timeout/cleanup for unclaimed incidents older than the configured limit (without deleting active `In Progress` interventions).

### 7. CBA Settings (server-side)

- [x] `kolmip_missions_enabled` (`CHECKBOX`) — enable/disable the dynamic mission generator.
- [x] `kolmip_missions_maxActive` (`SLIDER`, e.g., 1–10, default 2) — maximum number of simultaneous active dynamic incidents.
- [x] `kolmip_missions_spawnInterval` (`SLIDER` or min/max, seconds) — minimum interval between spawn attempts (with small random jitter).
- [x] `kolmip_missions_minPlayerDistance` (`SLIDER`, default 150–200 m) — minimum spawn-point distance from players.
- [x] `kolmip_missions_autoDispatchMode` (`LIST`: `AutoWhenNoDispatcher`, `AlwaysNearest`, `ManualOnly`) — auto-dispatch assignment behavior.
- [x] `kolmip_missions_excludeBusyPatrols` (`CHECKBOX`, default `true`) — whether `findNearestPatrol` skips officers currently assigned to an open incident.
- [x] `kolmip_missions_cleanupDelay` / `unclaimedTimeout` (`SLIDER`) — post-completion cleanup delay and timeout for unclaimed incidents.
- [x] `kolmip_missions_enableDefault_*` (`CHECKBOX` per type or toggle for higher-intensity events like `gang_shooting`) — enable/disable default mission types.
- [x] `kolmip_missions_debug` (`CHECKBOX`, default `false`) — RPT debug logging (point selection, skipped attempts, `findNearestPatrol` results, cleanup).

### 8. Localization, Documentation, and Validation

- [x] Add all module names, arguments, categories, default mission titles/descriptions, and CBA settings to `stringtable.xml` (EN and PL) using `STR_KOLMIP_{Component}_{Key}` IDs.
- [x] Validate with `hemtt check` and `python tools/stringtable_validator.py`.
- [ ] Verify in SP, self-hosted MP, and dedicated server (including JIP):
  - `kolmip_common_fnc_findNearestPatrol` (0 officers, 1 player, multiple players, excluding busy units, dead units),
  - category filtering, spawn-point cooldowns, and `minPlayerDistance`,
  - all default missions (especially `isWanted` DB entries for `wanted_vehicle` and road driving),
  - custom missions (loadout, vehicle customization/cargo, crew seating, rotation relative to spawn point, waypoints, `OnSpawnCode`, fresh DB records, template cleanup),
  - auto-dispatch with and without a dispatcher (solo), tablet/marker sync, incident completion, and safe object/group cleanup.

### 9. Dialogue System for Dynamic Missions

> Implemented in `addons/dialogue`: an ACE **Talk** action opens a custom window. Custom missions add questions with `kolmip_dialogue_fnc_registerScenarioServer`.

- [x] Design a dialogue system for dynamic missions and encounters so officers can ask contextual questions (e.g., "What are you doing here?", "Why were you arguing?", and other scenario-specific prompts).
- [x] Prototype initial dialogue interactions using ACE interactions (fastest path for testing mission flow and responses).
- [x] Plan and evaluate a dedicated custom GUI for richer, branching dialogues to replace or extend the ACE-based prototype.
- [ ] Evaluate displaying NPC replies as overhead text using CQB Interactions (soft dependency) for better immersion.
- [x] Support scenario-specific dialogue lines and outcomes integrated with dynamic mission types (e.g., `disturbance`, `drug_dealing`, `theft`) and custom missions.

---

## Phase 11 - Add crowd spawning modules

- [x] Create `civilianspawner` addon (`kolmip_civilianspawner`) with Eden modules `Civilian Spawner` (`moduleCivilianSpawner`) and `Civilian Location Point` (`moduleCivilianPoint`).
- [x] Populate the Eden-configured module area (`canSetArea`, `canSetAreaShape`) using synchronized civilian unit and vehicle templates, preserving loadouts, vehicle customization, and cargo while deleting template entities after extraction.
- [x] Add spawner attributes for civilian amount, vehicle amount, and waypoints per route (1–10), and location point attribute for role (`Target Point`, `Waypoint`, or `Both`).
- [x] Generate looping infinite routes between location modules at slow (`LIMITED`) speed without altering AI behavior, and automatically respawn replacements on entity death using a staggered server-side spawn queue.
- [x] Add optional player-in-range activation (`SpawnOnlyWhenPlayerInRange` + `PlayerDetectionRange` area extender) with step-by-step despawning when players leave, plus `MinPlayerSpawnDistance` (default `100 m`) so civilians and vehicles never spawn too close to players.
- [ ] Verify civilian spawning, template cleanup, waypoint looping across target/waypoint/both modules, death respawns, proximity activation/step-by-step despawning, minimum spawn distance, and SP / self-hosted MP / dedicated server network behavior in-game.

## Phase 12 - Write documenatation

## Phase 13 - Create MAP

## Phase 14 - Roleplay Items and 3D Models

- [ ] Prepare and integrate custom 3D models and assets (user-provided `.p3d`, textures, `.rvmat`) for roleplay items and props.
- [ ] Add contraband and economy items, including:
  - [ ] Drug baggies and other contraband items.
  - [ ] Cash / money stacks.
  - [ ] Additional roleplay and evidence items (e.g., illegal goods, props for encounters and crime scenes).
- [ ] Configure inventory items (`CfgWeapons`) and placeable/ground world objects (`CfgVehicles`) so items can appear in inventories, vehicles, and mission scenes.
- [ ] Add English and Polish localizations in `stringtable.xml` using standard `STR_KOLMIP_{Component}_{Key}` IDs.
- [ ] Plan optional integration with dynamic missions (e.g., `drug_dealing`, `theft`), civilian inventories, and police evidence workflows.

TODO phases 3, 4, and 6 split the database/tablet, vehicle-registration, and interaction work described in Specification Phase 3. TODO phase 5 covers the Eden/Zeus configuration described in Specification Phase 4; the vehicle-specific registration module is planned in phase 4 so manual registration can precede dynamic encounters.

## Architecture Review: Tablet, Database, and Interactions

Static code review only. This does not confirm in-game behavior, multiplayer operation, or network request security.

### Responsibility Split

- `database`: server-side person and vehicle tables, read/write/delete/search API, CBA transport, and record registration. Data is held in server memory for the duration of the mission and is not persisted between missions.
- `tablet`: the item and interface, search, record display and editing, and Eden/Zeus modules. As specified in Phase 8, ACE vehicle checks and their result display remain in the tablet.
- `interactions`: AI encounters, person checks, stopping/releasing, AI reactions, civilian profiles, and registration of encountered vehicles.
- `main`: shared macros and base configuration; no domain logic for the tablet, database, or encounters.

The main boundaries are sensible, and there is no reason to merge these addons. The point of overlap is vehicle checking: the action and result are in `tablet`, while encounter registration is in `interactions`. Keep the current split defined in Phase 8; do not duplicate registration logic in the tablet.

### Simplifications to Consider

- [x] Extract shared search-state and asynchronous callback handling for tablet person and vehicle searches; keep record mapping and renderers separate.
- [x] Extract a private client request transport helper for database query, get, save, and delete operations; keep local execution paths, server handlers, validation, and side effects separate.
- [x] Add helpers for registering similar person ACE actions and resolving a person from a unit or vehicle driver in arrest, release, and purpose handling; keep action-specific validation.
- [x] Keep the thin domain aliases for person and vehicle lookups; they do not duplicate the generic record and query implementations.
- [x] Keep registerConfiguredPersonEden as an event adapter; no behavior-preserving simplification of status/reason passing was needed.

No files were identified as clear duplicates that can safely be removed. Some patterns repeat, but the operations and adapters have distinct contracts.

### Verification and Security

- [x] Complete secure server-side verification of database request senders; permission checks in the UI/client are for convenience only.
- [ ] Verify tablet authorization, search, and updates, as well as encounter registration, in single-player and on a dedicated server, including players joining mid-mission.
- [ ] During any future refactor, preserve parameter validation, person/vehicle ownership consistency, and existing network restrictions; a static simplification must not be treated as a functional test.
