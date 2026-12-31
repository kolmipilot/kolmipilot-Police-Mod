#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Runs a tablet database search and handles shared asynchronous UI state.
 *
 * Arguments:
 * 0: Search criteria <HASHMAP>
 * 1: Previously selected record ID <STRING>
 * 2: Tab when the search started <NUMBER>
 * 3: Search vehicles instead of persons <BOOL>
 * 4: Result callback [results, previousId, success] <CODE>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_criteria", createHashMap, [createHashMap]],
    ["_previousId", "", [""]],
    ["_requestTab", 0, [0]],
    ["_searchVehicles", false, [false]],
    ["_onResults", {}, [{}]],
    ["_offset", 0, [0]]
];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display || GVAR(isSearching)) exitWith {};

GVAR(isSearching) = true;
[LLSTRING(Status_Searching), "loading"] call FUNC(setStatus);
(_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlEnable false;

private _callback = {
    params ["_data", "_args", "_success"];
    _data params [["_results", [], [[]]], ["_hasMore", false, [false]]];
    _args params ["_previousId", "_requestTab", "_onResults", "_offset"];

    GVAR(isSearching) = false;
    private _display = uiNamespace getVariable [QGVAR(display), displayNull];
    if (isNull _display) exitWith {};

    if (_requestTab != GVAR(currentTab)) exitWith {
        (_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlEnable true;
        [] call FUNC(searchPersons);
    };

    [_results, _previousId, _success, _offset] call _onResults;

    private _list = _display displayCtrl IDC_TABLET_LIST_PERSONS;
    if (_success && _hasMore) then {
        private _row = _list lbAdd LLSTRING(List_LoadMore);
        _list lbSetData [_row, ROW_LOAD_MORE];
        _list lbSetColor [_row, [0.45, 0.75, 1, 1]];
    };

};
private _callbackArgs = [_previousId, _requestTab, _onResults, _offset];

if (_searchVehicles) then {
    [_criteria, _callback, _callbackArgs, -1, _offset] call EFUNC(database,searchVehicles);
} else {
    [_criteria, _callback, _callbackArgs, -1, _offset] call EFUNC(database,searchPersons);
};
