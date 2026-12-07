#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Queues a staggered civilian or vehicle spawn on the server while the spawner is active.
 *
 * Arguments:
 * 0: Spawner ID <STRING>
 * 1: Spawn type ("unit" | "vehicle") <STRING>
 * 2: Delay in seconds before entering queue <NUMBER> (default: 0)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_spawnerId", "", [""]],
    ["_spawnType", "", [""]],
    ["_delay", 0, [0]]
];
if (!isServer || {_spawnerId isEqualTo ""} || {!(_spawnType in ["unit", "vehicle"])}) exitWith {};
if (isNil QGVAR(spawners)) exitWith {};

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0 || {!(_spawner getOrDefault ["isActive", false])}) exitWith {};

private _pendingKey = ["pendingUnitSpawns", "pendingVehicleSpawns"] select (_spawnType isEqualTo "vehicle");
private _activeKey = ["activeUnits", "activeVehicles"] select (_spawnType isEqualTo "vehicle");
private _limitKey = ["civilianCount", "vehicleCount"] select (_spawnType isEqualTo "vehicle");

private _pending = _spawner getOrDefault [_pendingKey, 0];
private _active = count (_spawner getOrDefault [_activeKey, []]);
private _limit = _spawner getOrDefault [_limitKey, 0];
if ((_active + _pending) >= _limit) exitWith {};

_spawner set [_pendingKey, _pending + 1];
private _epoch = _spawner getOrDefault ["activationEpoch", 0];

private _fnc_pushQueue = {
    params ["_spawnerId", "_spawnType", "_epoch"];
    if (isNil QGVAR(spawners)) exitWith {};
    private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
    if (
        count _spawner == 0
        || {!(_spawner getOrDefault ["isActive", false])}
        || {(_spawner getOrDefault ["activationEpoch", 0]) != _epoch}
    ) exitWith {};

    if (isNil QGVAR(spawnQueue)) then {
        GVAR(spawnQueue) = [];
    };
    GVAR(spawnQueue) pushBack [_spawnerId, _spawnType];

    if (isNil QGVAR(spawnPFH) || {GVAR(spawnPFH) < 0}) then {
        GVAR(spawnPFH) = [
            {
                call FUNC(processSpawnQueueServer);
            },
            0.1,
            []
        ] call CBA_fnc_addPerFrameHandler;
    };
};

if (_delay > 0) then {
    [_fnc_pushQueue, [_spawnerId, _spawnType, _epoch], _delay] call CBA_fnc_waitAndExecute;
} else {
    [_spawnerId, _spawnType, _epoch] call _fnc_pushQueue;
};
