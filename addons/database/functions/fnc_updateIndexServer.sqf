#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Keeps lookup indexes and cached search text in step with a record change.
 *
 * Arguments:
 * 0: Table <HASHMAP>
 * 1: Record ID <STRING>
 * 2: Previous record, empty when new <HASHMAP>
 * 3: New record, empty when deleted <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_table", "_recordId", "_oldRecord", "_newRecord"];

{
    // _x = field name, _y = map of value to record ID
    private _oldValue = _oldRecord getOrDefault [_x, ""];
    private _newValue = _newRecord getOrDefault [_x, ""];
    if (_oldValue isNotEqualTo "" && {_oldValue isNotEqualTo _newValue} && {(_y getOrDefault [_oldValue, ""]) isEqualTo _recordId}) then {
        _y deleteAt _oldValue;
    };
    if (_newValue isNotEqualTo "") then {
        _y set [_newValue, _recordId];
    };
} forEach (_table get "indexes");

private _searchText = _table get "searchText";
if (count _newRecord == 0) then {
    _searchText deleteAt _recordId;
} else {
    private _values = (_table get "searchFields") apply {
        private _value = _newRecord getOrDefault [_x, ""];
        if (_value isEqualType "") then { _value } else { str _value }
    };
    // Line breaks keep a search from matching across two fields.
    _searchText set [_recordId, toLower (_values joinString endl)];
};
