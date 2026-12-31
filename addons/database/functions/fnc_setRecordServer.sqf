#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Inserts or updates a record in a server table. Generates primary key if missing.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record data <HASHMAP>
 *
 * Return Value:
 * [Success, RecordId] <ARRAY>
 *
 * Example:
 * private _res = ["persons", _personData] call FUNC(setRecordServer);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_recordData", createHashMap, [createHashMap]]
];

if (!isServer || _tableName isEqualTo "" || count _recordData == 0) exitWith { [false, ""] };

if (_tableName isEqualTo "vehicles") exitWith {
    [_recordData] call FUNC(saveVehicleRecordServer)
};

private _table = [_tableName] call FUNC(getTableServer);
if (isNil "_table") exitWith { [false, ""] };

private _primaryKey = _table get "primaryKey";
private _recordId = _recordData getOrDefault [_primaryKey, ""];
if (_recordId isEqualTo "") then {
    private _nextId = _table get "nextId";
    _recordId = format ["%1_%2", toUpper _tableName, _nextId];
    _table set ["nextId", _nextId + 1];
};
if (_recordId isEqualType 0) then { _recordId = str _recordId };
_recordData set [_primaryKey, _recordId];

private _records = _table get "records";
private _previous = _records getOrDefault [_recordId, createHashMap];
private _record = +_recordData;
_record set ["revision", (_previous getOrDefault ["revision", 0]) + 1];
_records set [_recordId, _record];
[_table, _recordId, _previous, _record] call FUNC(updateIndexServer);

if (GVAR(debug)) then {
    [format ["setRecordServer: Record '%1' saved in '%2'", _recordId, _tableName]] call FUNC(log);
};

[true, _recordId]
