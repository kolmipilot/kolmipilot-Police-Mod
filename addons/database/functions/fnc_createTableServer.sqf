#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Creates a new table in the server database if it does not already exist.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Primary key field name <STRING> (Default: "id")
 *
 * Return Value:
 * Table HashMap <HASHMAP>
 *
 * Example:
 * ["persons", "id"] call FUNC(createTableServer);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_primaryKey", "id", [""]],
    ["_indexedFields", [], [[]]],
    ["_searchFields", ["id", "name"], [[]]],
    ["_summaryFields", [], [[]]]
];

if (!isServer || _tableName isEqualTo "") exitWith { createHashMap };

if (isNil QGVAR(tables)) then {
    GVAR(tables) = createHashMap;
};
if (_tableName in GVAR(tables)) exitWith { GVAR(tables) get _tableName };

private _indexes = createHashMap;
{ _indexes set [_x, createHashMap] } forEach _indexedFields;

private _table = createHashMapFromArray [
    ["name", _tableName],
    ["primaryKey", _primaryKey],
    ["records", createHashMap],
    ["indexes", _indexes],
    ["searchFields", _searchFields],
    ["summaryFields", _summaryFields],
    ["searchText", createHashMap],
    ["nextId", 1000]
];
GVAR(tables) set [_tableName, _table];

if (GVAR(debug)) then {
    [format ["Created table '%1' with primary key '%2'", _tableName, _primaryKey]] call FUNC(log);
};

_table
