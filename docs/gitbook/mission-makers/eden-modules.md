# Eden Modules

All Eden modules are located under the **Police Mod** category.

## Configure Person (`kolmip_tablet_moduleConfigurePerson`)

Synchronize the module with one or more units, AI or players, and choose **Innocent**, **Wanted**, **Police** or **EMS**. You can add a warrant reason and a danger level from 0 to 10. The dispatcher role is a separate option, so it can be combined with any status.

## Register Vehicle (`kolmip_tablet_moduleRegisterVehicle`)

Synchronize the module with a vehicle and, if you want an owner, with a person. You can also type the owner's record ID or player UID.

- The plate needs 3 to 10 letters, digits or hyphens and must be unique.
- The vehicle type is civilian, police or EMS.
- Wanted status, a wanted reason and notes are optional.

## Vehicle Spawner (`kolmip_vehiclespawner_moduleVehicleSpawner`)

1. Synchronize one or more cars. They become templates and are hidden at mission start.
2. Synchronize any other object. It becomes a terminal with a scroll-menu action for each template.

A copy appears at the module position with the template's cargo and appearance, and it is added to the database. A vehicle within 2 m of the module is replaced.

## Civilian Spawner (`kolmip_civilianspawner_moduleCivilianSpawner`) & Location Point (`kolmip_civilianspawner_moduleCivilianPoint`)

Set the module area in Eden and synchronize unit and vehicle templates. People and vehicles move in loops between **Civilian Location Point** modules inside the area.

- **Counts:** the number of people and vehicles that stay active. Losses are replaced.
- **Waypoints per route:** 1 to 10.
- **Point type:** target, waypoint or both.
- **Spawn only when player in range:** people appear when a player enters the area plus the detection range, and are removed step by step after all players leave.
- **Minimum distance from players:** prevents people from appearing in front of a player.

## Police Car Park (`kolmip_towing_moduleImpound`)

Towed vehicles are moved to a free place within the radius of the module, facing its direction. You can place several modules. The first one with a free place is used. Without this module, towed vehicles are removed.

## Dynamic Interventions

The modules **Mission Spawn Point**, **Custom Mission** and **Mission Director** are described in [Dynamic Interventions](dynamic-interventions.md).
