#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers a newly spawned dynamic mission in the server-side active missions registry
 *              and marks its spawn point as occupied.
 *
 * Arguments:
 * 0: Mission type identifier <STRING>
 * 1: Mission source ("default" or "custom") <STRING>
 * 2: Spawn point identifier <STRING> (Default: "")
 * 3: Spawned objects to track for cleanup <ARRAY> (Default: [])
 * 4: Spawned groups to track for cleanup <ARRAY> (Default: [])
 * 5: Optional cleanup callback code receiving [_missionId, _mission] <CODE> (Default: {})
 * 6: Optional mission metadata hashmap <HASHMAP> (Default: createHashMap)
 *
 * Return Value:
 * Generated mission ID, or "" if registration failed <STRING>
 *
 * Public: No
 */

if (!isServer) exitWith { "" };

params [
    ["_type", "", [""]],
    ["_source", "default", [""]],
    ["_spawnPointId", "", [""]],
    ["_objects", [], [[]]],
    ["_groups", [], [[]]],
    ["_cleanupFn", {}, [{}]],
    ["_data", createHashMap, [createHashMap]]
];

if (_type isEqualTo "") exitWith { "" };

if (isNil QGVAR(missionCounter)) then {
    GVAR(missionCounter) = 0;
};
GVAR(missionCounter) = GVAR(missionCounter) + 1;
private _missionId = format ["mission_%1", GVAR(missionCounter)];

{
    if (!isNull _x) then {
        _x setVariable [QGVAR(missionId), _missionId];
    };
} forEach _objects;

{
    if (!isNull _x) then {
        _x setVariable [QGVAR(missionId), _missionId];
    };
} forEach _groups;

private _mission = createHashMapFromArray [
    ["id", _missionId],
    ["type", _type],
    ["source", _source],
    ["spawnPointId", _spawnPointId],
    ["state", "active"],
    ["createdAt", CBA_missionTime],
    ["completedAt", -1],
    ["incidentId", ""],
    ["objects", _objects],
    ["groups", _groups],
    ["cleanupFn", _cleanupFn],
    ["onArrivalFn", _data getOrDefault ["onArrivalFn", {}]],
    ["tickFn", _data getOrDefault ["tickFn", {}]],
    ["arrived", false],
    ["hasPeople", _objects findIf { _x isKindOf "CAManBase" } != -1],
    ["center", _data getOrDefault ["pos", [0, 0, 0]]],
    ["recordIds", []],
    ["nextDispatchTry", 0],
    ["data", _data]
];

GVAR(activeMissions) set [_missionId, _mission];

if (_spawnPointId isNotEqualTo "" && {_spawnPointId in GVAR(spawnPoints)}) then {
    private _spawnPoint = GVAR(spawnPoints) get _spawnPointId;
    _spawnPoint set ["occupiedBy", _missionId];
    _spawnPoint set ["lastUsed", CBA_missionTime];
};

[QGVAR(missionCreated), [_missionId, _mission]] call CBA_fnc_localEvent;

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format [
        "Registered active mission '%1' (type='%2', source='%3', spawnPoint='%4', objects=%5, groups=%6)",
        _missionId,
        _type,
        _source,
        _spawnPointId,
        count _objects,
        count _groups
    ]] call FUNC(log);
};

_missionId
