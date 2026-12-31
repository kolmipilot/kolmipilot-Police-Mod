# Dynamic Interventions

The generator creates police interventions during the mission, reports them in Dispatch and removes them when they are finished. It runs on the server.

## Mission Spawn Point (`kolmip_missions_moduleMissionSpawnPoint`)

Place at least one module where an intervention may appear and choose its location categories. The generator uses only points that match the intervention, are free and are far enough from players.

| Intervention | ID | What happens |
| --- | --- | --- |
| Wanted vehicle | `wanted_vehicle` | A wanted driver travels in a registered, wanted vehicle |
| Reckless driving | `reckless_driving` | A driver speeds around the area |
| Drug dealing | `drug_dealing` | Two people meet, one carries a bag with contraband |
| Disturbance | `disturbance` | Two people argue about a debt, parking, noise or jealousy |
| Theft | `theft` | A person carries stolen items, sometimes with a vehicle nearby |
| Gang shooting | `gang_shooting` | Two armed groups wait and start fighting when police arrive |

## Lifecycle

1. The incident appears in Dispatch and is assigned according to the dispatch mode.
2. Suspects react when an officer reaches the arrival distance.
3. The incident ends when it is completed in the tablet, when the situation is resolved, or when nobody takes it before the time limit.
4. People and vehicles are removed after the cleanup delay, but not while a player is nearby.

Records of generated people are removed too, unless an officer changed them.

## Mission Director (`kolmip_missions_moduleMissionDirector`)

The module replaces the CBA settings in one mission: the generator switch, the dispatch mode, the limit, the interval and each built-in intervention. When it is synchronized with a trigger, it works only while the trigger is active.

## Custom Mission (`kolmip_missions_moduleCustomMission`)

1. Build a scene in Eden with units, vehicles and props.
2. Synchronize everything with the module.
3. Choose the location categories, title and description. Text or a stringtable key is accepted.

At mission start the scene is saved and removed. The generator later builds it at a matching spawn point, rotated to the direction of that point. Waypoints and equipment are kept. The Init fields of the units are not copied by the game, so use **On spawn code** instead. The code runs on the server with these parameters:

```sqf
params ["_missionId", "_position", "_direction", "_units", "_vehicles", "_props", "_groups"];
```

## Dialogue for a Custom Mission

Tag a person in **On spawn code** and register the questions once on the server. An intervention can have up to three questions.

```sqf
["my_scenario", [
    ["What did you see?", ["A red car.", "Nothing, officer."]],
    ["Where did it go?", ["To the port."]]
]] call kolmip_dialogue_fnc_registerScenarioServer;

(_units select 0) setVariable ["kolmip_interactions_scenario", "my_scenario"];
```

Questions and answers can be plain text or stringtable keys. One answer is picked at random. To make a person behave like an offender without a database record, also set `kolmip_interactions_isOffender` to `true` before the first contact.
