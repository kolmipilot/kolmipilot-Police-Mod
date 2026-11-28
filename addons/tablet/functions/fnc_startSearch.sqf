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
    ["_onResults", {}, [{}]]
];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display || {GVAR(isSearching)}) exitWith {};

GVAR(isSearching) = true;
[LLSTRING(Status_Searching), "loading"] call FUNC(setStatus);
(_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlEnable false;

private _callback = {
    params ["_results", "_args", "_success"];
    _args params ["_previousId", "_requestTab", "_onResults"];

    GVAR(isSearching) = false;
    private _display = uiNamespace getVariable [QGVAR(display), displayNull];
    if (isNull _display) exitWith {};

    if (_requestTab != GVAR(currentTab)) exitWith {
        call FUNC(searchPersons);
    };

    [_results, _previousId, _success] call _onResults;
};
private _callbackArgs = [_previousId, _requestTab, _onResults];

if (_searchVehicles) then {
    [_criteria, _callback, _callbackArgs] call EFUNC(database,searchVehicles);
} else {
    [_criteria, _callback, _callbackArgs] call EFUNC(database,searchPersons);
};
