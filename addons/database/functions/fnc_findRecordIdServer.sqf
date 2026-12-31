#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds a record ID through an indexed field without scanning the table.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Indexed field <STRING>
 * 2: Value <STRING>
 *
 * Return Value:
 * Record ID or empty string <STRING>
 *
 * Public: No
 */

params [
    ["_tableName", "", [""]],
    ["_field", "", [""]],
    ["_value", "", [""]]
];
if (!isServer || _value isEqualTo "") exitWith { "" };

private _table = [_tableName] call FUNC(getTableServer);
if (isNil "_table") exitWith { "" };

private _index = (_table get "indexes") getOrDefault [_field, createHashMap];
_index getOrDefault [_value, ""]
