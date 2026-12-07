# Tasks & Development Progress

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

- [ ] Design a radial or other intuitive quick-selection menu for the sidearm, taser, and police baton, without opening the inventory.
- [ ] Support equipment stored in the player's backpack and prevent unintended item or weapon loss during switching.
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
- [ ] Restrict tablet functionality and database requests/updates to server-authorized police officers; the server now stores police assignments privately, but requester verification still relies on client-supplied CBA server-event fields and needs secure sender validation.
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
- [ ] Fix overlaping windows, change warranty, add wyrok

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

- [ ] Wbk mele remoteExec and spawn to scheduler, if possible, mayaby some fucntions needs to be called scheduled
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

- [ ] Make functions, alghortims and other needed stuff to implement full system specifacted in `DynamicInteractionSystem.md`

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

## Phase 10 - Add dynamicly generated muissios

## Phase 11 - Add crowd spawning modules

- [x] Create `civilianspawner` addon (`kolmip_civilianspawner`) with Eden modules `Civilian Spawner` (`moduleCivilianSpawner`) and `Civilian Location Point` (`moduleCivilianPoint`).
- [x] Populate the Eden-configured module area (`canSetArea`, `canSetAreaShape`) using synchronized civilian unit and vehicle templates, preserving loadouts, vehicle customization, and cargo while deleting template entities after extraction.
- [x] Add spawner attributes for civilian amount, vehicle amount, and waypoints per route (1–10), and location point attribute for role (`Target Point`, `Waypoint`, or `Both`).
- [x] Generate looping infinite routes between location modules at slow (`LIMITED`) speed without altering AI behavior, and automatically respawn replacements on entity death using a staggered server-side spawn queue.
- [x] Add optional player-in-range activation (`SpawnOnlyWhenPlayerInRange` + `PlayerDetectionRange` area extender) with step-by-step despawning when players leave, plus `MinPlayerSpawnDistance` (default `100 m`) so civilians and vehicles never spawn too close to players.
- [ ] Verify civilian spawning, template cleanup, waypoint looping across target/waypoint/both modules, death respawns, proximity activation/step-by-step despawning, minimum spawn distance, and SP / self-hosted MP / dedicated server network behavior in-game.

## Phase 12 - Write documenatation

## Phase 13 - Create MAP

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

- [ ] Complete secure server-side verification of database request senders; permission checks in the UI/client are for convenience only.
- [ ] Verify tablet authorization, search, and updates, as well as encounter registration, in single-player and on a dedicated server, including players joining mid-mission.
- [ ] During any future refactor, preserve parameter validation, person/vehicle ownership consistency, and existing network restrictions; a static simplification must not be treated as a functional test.
