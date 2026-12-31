#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Changes selected fields of one record, leaving all other fields as they are.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record ID <STRING>
 * 2: Changed fields <HASHMAP>
 * 3: Mark as edited by an officer <BOOL> (Default: false)
 *
 * Return Value:
 * [success, updated record] <ARRAY>
 *
 * Public: No
 */

params [
    ["_tableName", "", [""]],
    ["_recordId", "", [""]],
    ["_changes", createHashMap, [createHashMap]],
    ["_byOfficer", false, [false]]
];
if (!isServer || count _changes == 0) exitWith { [false, createHashMap] };

private _record = [_tableName, _recordId] call FUNC(getRecordServer);
if (count _record == 0) exitWith { [false, createHashMap] };

_record merge [_changes, true];
if (_byOfficer) then {
    // Edited records survive the cleanup of generated missions.
    _record set ["edited", true];
};

private _result = [_tableName, _record] call FUNC(setRecordServer);
if !(_result select 0) exitWith { [false, createHashMap] };

if (_tableName isEqualTo "persons") then {
    [_record] call FUNC(syncUnitStateServer);
};
[_tableName, _recordId, "save"] call FUNC(notifyChangeServer);

[true, [_tableName, _recordId] call FUNC(getRecordServer)]
