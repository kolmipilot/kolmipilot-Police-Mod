#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Queries a database table asynchronously.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Search criteria <HASHMAP> (Default: empty HashMap)
 * 2: Callback code [results, customArgs, success] <CODE> (Default: {})
 * 3: Custom arguments <ANY> (Default: [])
 * 4: Max results <NUMBER> (Default: -1 for setting value)
 *
 * Return Value:
 * Request ID or results if local server call <ANY>
 *
 * Example:
 * ["persons", createHashMapFromArray [["isWanted", true]], {
 *     params ["_results", "_args", "_success"];
 *     diag_log format ["Found: %1", count _results];
 * }] call FUNC(query);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_criteria", createHashMap, [createHashMap]],
    ["_callback", {}, [{}]],
    ["_customArgs", []],
    ["_maxResults", -1, [0]],
    ["_offset", 0, [0]]
];

if (_tableName isEqualTo "") exitWith { "" };

if (_maxResults <= 0) then {
    _maxResults = GVAR(maxSearchResults);
};

[
    QGVAR(queryServer),
    [player, _tableName, _criteria, _maxResults, _offset],
    _callback,
    _customArgs,
    [[], false]
] call FUNC(requestServer)
