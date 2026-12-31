#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Executes a mission definition's spawnFn at the selected spawn point,
 *              validates the returned payload, registers the active mission, and raises
 *              a server-local missionReady event for Dispatch integration.
 *
 * Arguments:
 * 0: Mission definition hashmap <HASHMAP>
 * 1: Selected spawn point hashmap <HASHMAP>
 *
 * Return Value:
 * Registered mission ID, or "" if spawning failed or was aborted <STRING>
 *
 * Public: No
 */

if (!isServer) exitWith { "" };

params [
    ["_missionDef", createHashMap, [createHashMap]],
    ["_spawnPoint", createHashMap, [createHashMap]]
];

private _id = _missionDef getOrDefault ["id", ""];
private _spawnFn = _missionDef getOrDefault ["spawnFn", {}];
if (_id isEqualTo "" || {!(_spawnFn isEqualType {})} || {_spawnFn isEqualTo {}}) exitWith { "" };

private _spawnPointId = _spawnPoint getOrDefault ["id", ""];
private _classPools = [] call FUNC(getClassPoolsServer);
private _result = [_spawnPoint, _missionDef, _classPools] call _spawnFn;

if (isNil "_result" || {!(_result isEqualType createHashMap)} || {(count _result) isEqualTo 0}) exitWith {
    if (missionNamespace getVariable [QGVAR(debug), false]) then {
        [format ["Mission '%1' aborted spawn at spawn point '%2'", _id, _spawnPointId]] call FUNC(log);
    };
    ""
};

private _objects = _result getOrDefault ["objects", []];
private _groups = _result getOrDefault ["groups", []];
private _pos = _result getOrDefault ["pos", _spawnPoint getOrDefault ["pos", [0, 0, 0]]];
private _title = _result getOrDefault ["title", _missionDef getOrDefault ["title", _id]];
private _description = _result getOrDefault ["description", _missionDef getOrDefault ["description", ""]];
private _extraData = _result getOrDefault ["data", createHashMap];
if !(_extraData isEqualType createHashMap) then {
    _extraData = createHashMap;
};

private _missionData = createHashMapFromArray [
    ["pos", _pos],
    ["title", _title],
    ["description", _description],
    ["districtName", _spawnPoint getOrDefault ["districtName", ""]],
    ["autoDispatch", _missionDef getOrDefault ["autoDispatch", true]],
    ["onArrivalFn", _missionDef getOrDefault ["onArrivalFn", {}]],
    ["tickFn", _missionDef getOrDefault ["tickFn", {}]],
    ["extra", _extraData]
];

private _cleanupFn = _missionDef getOrDefault ["cleanupFn", {}];
private _missionId = [_id, _missionDef getOrDefault ["source", "default"], _spawnPointId, _objects, _groups, _cleanupFn, _missionData] call FUNC(registerMissionServer);
if (_missionId isEqualTo "") exitWith { "" };

private _mission = GVAR(activeMissions) get _missionId;
_missionDef set ["lastUsed", CBA_missionTime];
if (_missionData getOrDefault ["autoDispatch", true]) then {
    private _incidentId = [_missionId, _mission] call EFUNC(tablet,createSystemDispatchIncidentServer);
    _mission set ["incidentId", _incidentId];
};
[_missionId, _mission, _missionDef, _spawnPoint] call FUNC(runSpawnCodeServer);
[QGVAR(missionReady), [_missionId, _mission, _missionDef, _spawnPoint]] call CBA_fnc_localEvent;

_missionId
