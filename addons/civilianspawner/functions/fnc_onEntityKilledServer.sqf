#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Handles death of a spawned civilian unit or vehicle and schedules a replacement spawn.
 *
 * Arguments:
 * 0: Killed entity <OBJECT>
 * 1: Spawn type ("unit" | "vehicle") <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_entity", objNull, [objNull]],
    ["_spawnType", "", [""]]
];
if (!isServer || {isNull _entity} || {!(_spawnType in ["unit", "vehicle"])}) exitWith {};

private _entry = _entity getVariable [QGVAR(spawnEntry), []];
if (_entry isEqualTo [] || {_entry select 1}) exitWith {};

_entry set [1, true];
private _spawnerId = _entry select 0;

if (isNil QGVAR(spawners)) exitWith {};
private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0) exitWith {};

private _activeKey = ["activeUnits", "activeVehicles"] select (_spawnType isEqualTo "vehicle");
private _activeList = _spawner getOrDefault [_activeKey, []];
private _idx = _activeList find _entry;
if (_idx >= 0) then {
    _activeList deleteAt _idx;
};

if (_spawner getOrDefault ["isActive", false]) then {
    [_spawnerId, _spawnType, 3 + random 4] call FUNC(enqueueSpawnServer);
};
