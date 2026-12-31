#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Retrieves a record by ID from a database table asynchronously.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record ID <STRING|NUMBER>
 * 2: Callback code [record, customArgs, found] <CODE> (Default: {})
 * 3: Custom arguments <ANY> (Default: [])
 *
 * Return Value:
 * Request ID or record if local server call <ANY>
 *
 * Example:
 * ["persons", "P_1001", {
 *     params ["_record", "_args", "_found"];
 * }] call FUNC(getRecord);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_recordId", "", ["", 0]],
    ["_callback", {}, [{}]],
    ["_customArgs", []],
    ["_lookupField", "", [""]]
];

if (_tableName isEqualTo "" || _recordId isEqualTo "") exitWith { "" };
if (_recordId isEqualType 0) then { _recordId = str _recordId };

[
    QGVAR(getRecordServer),
    [player, _tableName, _recordId, _lookupField],
    _callback,
    _customArgs,
    createHashMap
] call FUNC(requestServer)
