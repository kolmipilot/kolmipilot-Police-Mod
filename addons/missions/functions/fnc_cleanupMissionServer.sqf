#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Cleans up an active dynamic mission, deletes tracked objects and empty groups,
 *              releases its spawn point, and removes it from the active missions registry.
 *
 * Arguments:
 * 0: Mission ID <STRING>
 *
 * Return Value:
 * True if the mission was found and cleaned up <BOOL>
 *
 * Public: No
 */

if (!isServer) exitWith { false };

params [["_missionId", "", [""]]];

if (_missionId isEqualTo "" || {!(_missionId in GVAR(activeMissions))}) exitWith { false };

private _mission = GVAR(activeMissions) get _missionId;
_mission set ["state", "cleaned"];

private _cleanupFn = _mission getOrDefault ["cleanupFn", {}];
if (_cleanupFn isEqualType {} && {_cleanupFn isNotEqualTo {}}) then {
    [_missionId, _mission] call _cleanupFn;
};

private _objects = _mission getOrDefault ["objects", []];
{
    if (!isNull _x && {!isPlayer _x}) then {
        deleteVehicle _x;
    };
} forEach _objects;

private _groups = _mission getOrDefault ["groups", []];
{
    if (!isNull _x && {(units _x) isEqualTo []}) then {
        deleteGroup _x;
    };
} forEach _groups;

private _spawnPointId = _mission getOrDefault ["spawnPointId", ""];
if (_spawnPointId isNotEqualTo "" && {_spawnPointId in GVAR(spawnPoints)}) then {
    private _spawnPoint = GVAR(spawnPoints) get _spawnPointId;
    if ((_spawnPoint getOrDefault ["occupiedBy", ""]) isEqualTo _missionId) then {
        _spawnPoint set ["occupiedBy", ""];
    };
    _spawnPoint set ["lastUsed", CBA_missionTime];
};

GVAR(activeMissions) deleteAt _missionId;

[QGVAR(missionCleaned), [_missionId, _mission]] call CBA_fnc_localEvent;

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format ["Cleaned up mission '%1' (spawnPoint='%2')", _missionId, _spawnPointId]] call FUNC(log);
};

true
