#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Processes one queued civilian or vehicle spawn per tick and stops the PFH when idle.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer) exitWith {};

if (isNil QGVAR(spawnQueue) || {GVAR(spawnQueue) isEqualTo []}) exitWith {
    if (!isNil QGVAR(spawnPFH) && {GVAR(spawnPFH) >= 0}) then {
        [GVAR(spawnPFH)] call CBA_fnc_removePerFrameHandler;
        GVAR(spawnPFH) = -1;
    };
};

private _next = GVAR(spawnQueue) deleteAt 0;
_next params [
    ["_spawnerId", "", [""]],
    ["_spawnType", "", [""]]
];

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner > 0 && {_spawner getOrDefault ["isActive", false]}) then {
    private _pendingKey = ["pendingUnitSpawns", "pendingVehicleSpawns"] select (_spawnType isEqualTo "vehicle");
    private _pending = (_spawner getOrDefault [_pendingKey, 0]) - 1;
    _spawner set [_pendingKey, _pending max 0];

    if (_spawnType isEqualTo "vehicle") then {
        [_spawnerId] call FUNC(spawnCivilianVehicleServer);
    } else {
        [_spawnerId] call FUNC(spawnCivilianUnitServer);
    };
};

if (GVAR(spawnQueue) isEqualTo [] && {!isNil QGVAR(spawnPFH)} && {GVAR(spawnPFH) >= 0}) then {
    [GVAR(spawnPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(spawnPFH) = -1;
};
