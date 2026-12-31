#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers a default dynamic mission definition in the server-side registry.
 *              Exact mission definitions are registered separately; this provides the shared
 *              schema and validation contract for spawnFn/cleanupFn and metadata.
 *
 * Arguments:
 * 0: Mission definition hashmap <HASHMAP>
 *    - "id" <STRING> (required)
 *    - "categories" <ARRAY> (optional, empty = any category)
 *    - "requiresRoad" <BOOL> (optional, default: false)
 *    - "weight" <NUMBER> (optional, default: 1)
 *    - "title" <STRING> (optional, stringtable key or literal)
 *    - "description" <STRING> (optional, stringtable key or literal)
 *    - "spawnFn" <CODE> (required, receives [_spawnPoint, _missionDef, _classPools], returns hashmap)
 *    - "cleanupFn" <CODE> (optional, receives [_missionId, _mission])
 *    - "autoDispatch" <BOOL> (optional, default: true)
 *    - "enabled" <BOOL> (optional, default: true)
 *    - "enabledSetting" <STRING> (optional, CBA setting var name checked live)
 *
 * Return Value:
 * True if registered successfully <BOOL>
 *
 * Public: Yes
 */

if (!isServer) exitWith { false };

params [["_rawDef", createHashMap, [createHashMap]]];

private _id = _rawDef getOrDefault ["id", ""];
if !(_id isEqualType "" && _id isNotEqualTo "") exitWith {
    if (missionNamespace getVariable [QGVAR(debug), false]) then {
        ["Rejected default mission definition: missing or invalid 'id'"] call FUNC(log);
    };
    false
};

private _spawnFn = _rawDef getOrDefault ["spawnFn", {}];
if !(_spawnFn isEqualType {} && {_spawnFn isNotEqualTo {}}) exitWith {
    if (missionNamespace getVariable [QGVAR(debug), false]) then {
        [format ["Rejected default mission definition '%1': missing or empty 'spawnFn'", _id]] call FUNC(log);
    };
    false
};

private _validCategories = LOCATION_CATEGORIES;
private _rawCategories = _rawDef getOrDefault ["categories", []];
if !(_rawCategories isEqualType []) then {
    _rawCategories = [];
};

private _categories = [];
{
    if (_x isEqualType "" && {_x in _validCategories}) then {
        _categories pushBackUnique _x;
    } else {
        if (missionNamespace getVariable [QGVAR(debug), false]) then {
            [format ["Mission '%1' ignored unknown location category '%2'", _id, _x]] call FUNC(log);
        };
    };
} forEach _rawCategories;

private _cleanupFn = _rawDef getOrDefault ["cleanupFn", {}];
if !(_cleanupFn isEqualType {}) then {
    _cleanupFn = {};
};

private _requiresRoad = _rawDef getOrDefault ["requiresRoad", false];
if !(_requiresRoad isEqualType true) then { _requiresRoad = false; };

private _autoDispatch = _rawDef getOrDefault ["autoDispatch", true];
if !(_autoDispatch isEqualType true) then { _autoDispatch = true; };

private _enabled = _rawDef getOrDefault ["enabled", true];
if !(_enabled isEqualType true) then { _enabled = true; };

private _enabledSetting = _rawDef getOrDefault ["enabledSetting", ""];
if !(_enabledSetting isEqualType "") then { _enabledSetting = ""; };

private _weight = (_rawDef getOrDefault ["weight", 1]) max 0;
private _title = _rawDef getOrDefault ["title", _id];
private _description = _rawDef getOrDefault ["description", ""];

private _onArrivalFn = _rawDef getOrDefault ["onArrivalFn", {}];
if !(_onArrivalFn isEqualType {}) then { _onArrivalFn = {}; };

private _tickFn = _rawDef getOrDefault ["tickFn", {}];
if !(_tickFn isEqualType {}) then { _tickFn = {}; };

private _missionDef = createHashMapFromArray [
    ["id", _id],
    ["categories", _categories],
    ["requiresRoad", _requiresRoad],
    ["weight", _weight],
    ["title", _title],
    ["description", _description],
    ["spawnFn", _spawnFn],
    ["cleanupFn", _cleanupFn],
    ["onArrivalFn", _onArrivalFn],
    ["tickFn", _tickFn],
    ["autoDispatch", _autoDispatch],
    ["enabled", _enabled],
    ["enabledSetting", _enabledSetting]
];

if (isNil QGVAR(defaultMissionDefs)) then {
    GVAR(defaultMissionDefs) = createHashMap;
};
GVAR(defaultMissionDefs) set [_id, _missionDef];

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format [
        "Registered default mission definition '%1' (categories=%2, requiresRoad=%3, weight=%4, autoDispatch=%5)",
        _id,
        _categories,
        _requiresRoad,
        _weight,
        _autoDispatch
    ]] call FUNC(log);
};

true
