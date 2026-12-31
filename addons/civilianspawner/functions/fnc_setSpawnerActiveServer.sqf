#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Activates or deactivates a civilian spawner, managing queued spawns and step-by-step despawning.
 *
 * Arguments:
 * 0: Spawner ID <STRING>
 * 1: Target active state <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_spawnerId", "", [""]],
    ["_active", false, [true]]
];
if (!isServer || _spawnerId isEqualTo "" || {isNil QGVAR(spawners)}) exitWith {};

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0) exitWith {};

private _wasActive = _spawner getOrDefault ["isActive", false];
if (_active isEqualTo _wasActive) exitWith {};

_spawner set ["isActive", _active];
_spawner set ["activationEpoch", (_spawner getOrDefault ["activationEpoch", 0]) + 1];

if (_active) exitWith {
    if (!isNil QGVAR(despawnQueue)) then {
        GVAR(despawnQueue) = GVAR(despawnQueue) select {(_x select 0) isNotEqualTo _spawnerId};
    };

    private _activeUnits = (_spawner getOrDefault ["activeUnits", []]) select {
        !(_x select 1) && {!isNull (_x select 3)} && {alive (_x select 3)}
    };
    _spawner set ["activeUnits", _activeUnits];

    private _activeVehicles = (_spawner getOrDefault ["activeVehicles", []]) select {
        !(_x select 1) && {!isNull (_x select 2)} && {alive (_x select 2)}
        && {!((_x select 2) getVariable [QEGVAR(towing,isTowed), false])}
    };
    _spawner set ["activeVehicles", _activeVehicles];

    private _neededUnits = ((_spawner getOrDefault ["civilianCount", 0]) - count _activeUnits - (_spawner getOrDefault ["pendingUnitSpawns", 0])) max 0;
    private _neededVehicles = ((_spawner getOrDefault ["vehicleCount", 0]) - count _activeVehicles - (_spawner getOrDefault ["pendingVehicleSpawns", 0])) max 0;

    for "_i" from 1 to _neededUnits do {
        [_spawnerId, "unit", 0] call FUNC(enqueueSpawnServer);
    };
    for "_i" from 1 to _neededVehicles do {
        [_spawnerId, "vehicle", 0] call FUNC(enqueueSpawnServer);
    };
};

if (!isNil QGVAR(spawnQueue)) then {
    GVAR(spawnQueue) = GVAR(spawnQueue) select {(_x select 0) isNotEqualTo _spawnerId};
};
_spawner set ["pendingUnitSpawns", 0];
_spawner set ["pendingVehicleSpawns", 0];

if (isNil QGVAR(despawnQueue)) then {
    GVAR(despawnQueue) = [];
};

{
    GVAR(despawnQueue) pushBack [_spawnerId, "unit", _x];
} forEach (_spawner getOrDefault ["activeUnits", []]);

{
    GVAR(despawnQueue) pushBack [_spawnerId, "vehicle", _x];
} forEach (_spawner getOrDefault ["activeVehicles", []]);

if (GVAR(despawnQueue) isNotEqualTo [] && {isNil QGVAR(despawnPFH) || {GVAR(despawnPFH) < 0}}) then {
    GVAR(despawnPFH) = [
        {
            call FUNC(processDespawnQueueServer);
        },
        0.2,
        []
    ] call CBA_fnc_addPerFrameHandler;
};
