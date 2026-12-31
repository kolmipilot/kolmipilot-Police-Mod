#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Validates and applies a field update sent by an officer.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Request ID <STRING>
 * 2: Client unit <OBJECT>
 * 3: Table name <STRING>
 * 4: Record ID <STRING>
 * 5: Changed fields <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requestId", "", [""]],
    ["_clientUnit", objNull, [objNull]],
    ["_tableName", "", [""]],
    ["_recordId", "", [""]],
    ["_changes", createHashMap, [createHashMap]]
];
if (!isServer || _requestId isEqualTo "") exitWith {};

// Field name to [expected type, maximum text length]
private _allowedFields = switch (_tableName) do {
    case "persons": {
        createHashMapFromArray [
            ["notes", ["", 4000]],
            ["drivingLicense", [false, 0]],
            ["gunLicense", [false, 0]],
            ["isWanted", [false, 0]],
            ["wantedReason", ["", 500]]
        ]
    };
    case "vehicles": {
        createHashMapFromArray [
            ["notes", ["", 4000]],
            ["isWanted", [false, 0]],
            ["wantedReason", ["", 500]]
        ]
    };
    default { createHashMap };
};

private _valid = [_senderOwner, _clientUnit] call FUNC(isAuthorizedServer) && {count _changes > 0};
{
    private _rule = _allowedFields getOrDefault [_x, []];
    if (_rule isEqualTo [] || {!(_y isEqualType (_rule select 0))} || {_y isEqualType "" && {count _y > (_rule select 1)}}) exitWith {
        _valid = false;
    };
} forEach _changes;

// Imprisoned records are closed for editing.
if (_valid && {_tableName isEqualTo "persons"}) then {
    _valid = !(([_tableName, _recordId] call FUNC(getRecordServer)) getOrDefault ["isImprisoned", false]);
};

private _result = if (_valid) then {
    [_tableName, _recordId, _changes, true] call FUNC(patchRecordServer)
} else {
    [false, createHashMap]
};
[_senderOwner, _requestId, _result select 0, [_recordId, _result select 1]] call FUNC(replyServer);
