#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Switches tabs in the police tablet interface.
 *
 * Arguments:
 * 0: Tab index (0: Persons, 1: Wanted, 2: Vehicles, 3: Dispatch) <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [1] call kolmip_tablet_fnc_setTab;
 *
 * Public: No
 */

params [["_tabIndex", 0, [0]]];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};

private _isPolice = [player] call EFUNC(common,isPolice);
private _isEMS = [player] call EFUNC(common,isEMS);
private _isDispatcher = [player] call EFUNC(database,isDispatcher);
if (_tabIndex in [0, 1, 2] && {!_isPolice}) then {
    _tabIndex = [0, 3] select (_isDispatcher || _isEMS);
};
if (_tabIndex == 3 && {!_isPolice} && {!_isDispatcher} && {!_isEMS}) exitWith {};

GVAR(currentTab) = _tabIndex;

private _tabPersons = _display displayCtrl IDC_TABLET_TAB_PERSONS;
private _tabWanted = _display displayCtrl IDC_TABLET_TAB_WANTED;
private _tabVehicles = _display displayCtrl IDC_TABLET_TAB_VEHICLES;
private _tabDispatch = _display displayCtrl IDC_TABLET_TAB_DISPATCH;

private _activeColor = [0.15, 0.35, 0.60, 1];
private _inactiveColor = [0.10, 0.18, 0.28, 1];

_tabPersons ctrlSetBackgroundColor ([_inactiveColor, _activeColor] select (_tabIndex == 0));
_tabWanted ctrlSetBackgroundColor ([_inactiveColor, _activeColor] select (_tabIndex == 1));
_tabVehicles ctrlSetBackgroundColor ([_inactiveColor, _activeColor] select (_tabIndex == 2));
_tabDispatch ctrlSetBackgroundColor ([_inactiveColor, _activeColor] select (_tabIndex == 3));
{
    _x ctrlShow _isPolice;
} forEach [
    _tabPersons,
    _tabWanted,
    _tabVehicles,
    _display displayCtrl IDC_TABLET_SEARCH_INPUT,
    _display displayCtrl IDC_TABLET_BTN_SEARCH,
    _display displayCtrl IDC_TABLET_BTN_CLEAR,
    _display displayCtrl IDC_TABLET_FILTER_WANTED
];
_tabDispatch ctrlShow (_isPolice || _isDispatcher || _isEMS);

(_display displayCtrl IDC_TABLET_SEARCH_INPUT) ctrlShow (_isPolice && _tabIndex != 3);
(_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlShow (_isPolice && _tabIndex != 3);
(_display displayCtrl IDC_TABLET_BTN_CLEAR) ctrlShow (_isPolice && _tabIndex != 3);
(_display displayCtrl IDC_TABLET_FILTER_WANTED) ctrlShow (_isPolice && {_tabIndex in [0, 1]});
(_display displayCtrl IDC_TABLET_LIST_PERSONS) ctrlShow (_isPolice || _isDispatcher || {_isEMS && _tabIndex == 3});
(_display displayCtrl IDC_TABLET_RESULTS_COUNT) ctrlShow (_isPolice && _tabIndex != 3);
(_display displayCtrl IDC_TABLET_DISPATCH_CREATE) ctrlShow (_tabIndex == 3 && {_isPolice || _isDispatcher});
(_display displayCtrl IDC_TABLET_DISPATCH_REFRESH) ctrlShow (_tabIndex == 3);

private _vehiclesGroup = _display displayCtrl IDC_TABLET_VEHICLES_GROUP;
_vehiclesGroup ctrlShow (_tabIndex == 2);
(_display displayCtrl IDC_TABLET_DISPATCH_GROUP) ctrlShow (_tabIndex == 3);
(_display displayCtrl IDC_TABLET_DISPATCH_ASSIGN) ctrlShow (_tabIndex == 3 && _isDispatcher);
(_display displayCtrl IDC_TABLET_DISPATCH_ROSTER) ctrlShow (_tabIndex == 3 && _isDispatcher);
(_display displayCtrl IDC_TABLET_DISPATCH_JOIN) ctrlShow (_tabIndex == 3 && {_isPolice || _isEMS});
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE) ctrlShow (_tabIndex == 3 && _isPolice);
(_display displayCtrl IDC_TABLET_DISPATCH_REQUEST_EMS) ctrlShow (_tabIndex == 3 && {_isDispatcher || _isPolice});
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE_EMS) ctrlShow (_tabIndex == 3 && _isEMS);

{
    _x ctrlSetTextColor ([[0.6, 0.68, 0.76, 1], [1, 1, 1, 1]] select (_tabIndex == _forEachIndex));
} forEach [_tabPersons, _tabWanted, _tabVehicles, _tabDispatch];
// A focused button changes its color, so the focus leaves the tabs. The list must not get it: it would cover the modals.
ctrlSetFocus (_display displayCtrl ([IDC_TABLET_BTN_SEARCH, IDC_TABLET_DISPATCH_REFRESH] select (_tabIndex == 3)));

if (_tabIndex == 3) then {
    (_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow false;
    (_display displayCtrl IDC_TABLET_RECORD_EMPTY_NOTICE) ctrlShow false;
    _vehiclesGroup ctrlShow false;
    call FUNC(refreshDispatchView);
} else {
    // Rows of the previous tab must not be opened with the wrong function.
    lbClear (_display displayCtrl IDC_TABLET_LIST_PERSONS);
    if (_tabIndex == 2) then {
        (_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow false;
        (_display displayCtrl IDC_TABLET_RECORD_EMPTY_NOTICE) ctrlShow false;
        if (GVAR(currentVehicleId) isEqualTo "") then {
            (_display displayCtrl IDC_TABLET_VEHICLE_EMPTY_NOTICE) ctrlShow true;
        };
        [] call FUNC(searchVehicles);
    } else {
        if (_tabIndex == 1) then {
            GVAR(filterWantedOnly) = true;
            (_display displayCtrl IDC_TABLET_FILTER_WANTED) ctrlSetText LLSTRING(Filter_ShowWanted);
        } else {
            GVAR(filterWantedOnly) = false;
            (_display displayCtrl IDC_TABLET_FILTER_WANTED) ctrlSetText LLSTRING(Filter_ShowAll);
        };

        // If currently showing a record, keep it; else show empty notice
        if (GVAR(currentRecordId) isNotEqualTo "") then {
            (_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow true;
            (_display displayCtrl IDC_TABLET_RECORD_EMPTY_NOTICE) ctrlShow false;
        } else {
            (_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow false;
            (_display displayCtrl IDC_TABLET_RECORD_EMPTY_NOTICE) ctrlShow true;
        };

        [] call FUNC(searchPersons);
    };
};
