#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Updates selected fields of a record on the server.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record ID <STRING>
 * 2: Changed fields <HASHMAP>
 * 3: Callback code [[recordId, updated record], customArgs, success] <CODE>
 * 4: Custom arguments <ANY>
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Public: No
 */

params [
    ["_tableName", "", [""]],
    ["_recordId", "", [""]],
    ["_changes", createHashMap, [createHashMap]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];
if (_recordId isEqualTo "" || {count _changes == 0}) exitWith { "" };

[
    QGVAR(patchRecordServer),
    [player, _tableName, _recordId, _changes],
    _callback,
    _customArgs,
    ["", createHashMap]
] call FUNC(requestServer)
