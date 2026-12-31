#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Queries a server table with criteria filters and limits result count.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Criteria <HASHMAP> (Default: empty HashMap)
 * 2: Max results <NUMBER> (Default: 50)
 *
 * Return Value:
 * [summary records, more results available] <ARRAY>
 *
 * Example:
 * private _wanted = ["persons", createHashMapFromArray [["isWanted", true]], 50] call FUNC(queryServer);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_criteria", createHashMap, [createHashMap]],
    ["_maxResults", 50, [0]],
    ["_offset", 0, [0]]
];

if (!isServer || _tableName isEqualTo "") exitWith { [[], false] };

private _table = [_tableName] call FUNC(getTableServer);
if (isNil "_table") exitWith { [[], false] };

private _limit = (round _maxResults) max 1 min (GVAR(maxSearchResults) max 1);
private _skip = (round _offset) max 0;
private _summaryFields = _table get "summaryFields";
private _searchTexts = _table get "searchText";

private _search = _criteria getOrDefault ["search", _criteria getOrDefault ["name", ""]];
_search = if (_search isEqualType "") then { toLower _search } else { "" };
private _filters = [];
{
    if !(_x in ["search", "name"]) then {
        _filters pushBack [_x, _y];
    };
} forEach _criteria;

private _results = [];
private _hasMore = false;
{
    private _record = _y;
    if (_search isNotEqualTo "" && {!(_search in (_searchTexts getOrDefault [_x, ""]))}) then { continue };
    if ((_filters findIf {
        _x params ["_field", "_expected"];
        private _value = _record getOrDefault [_field, ""];
        if (_expected isEqualType "") then {
            !((toLower _expected) in (toLower ([str _value, _value] select (_value isEqualType ""))))
        } else {
            _value isNotEqualTo _expected
        }
    }) != -1) then { continue };

    if (_skip > 0) then {
        _skip = _skip - 1;
        continue;
    };
    if (count _results >= _limit) then {
        _hasMore = true;
        break;
    };

    private _summary = createHashMap;
    {
        if (_x in _record) then {
            _summary set [_x, _record get _x];
        };
    } forEach _summaryFields;
    _results pushBack _summary;
} forEach (_table get "records");

[_results, _hasMore]
