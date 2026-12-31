#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Draws the incident list, selected record, and dispatcher roster.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display || {GVAR(currentTab) != 3}) exitWith {};

private _list = _display displayCtrl IDC_TABLET_LIST_PERSONS;
private _selectedId = GVAR(selectedDispatchIncident);
lbClear _list;
private _selectedIndex = -1;
{
    private _incident = _x;
    private _localizedStatus = switch (_incident getOrDefault ["status", ""]) do {
        case "Open": { LLSTRING(Dispatch_StatusOpen) };
        case "In Progress": { LLSTRING(Dispatch_StatusInProgress) };
        case "Completed": { LLSTRING(Dispatch_StatusCompleted) };
        default { "" };
    };
    private _row = _list lbAdd format ["[%1] %2", _localizedStatus, _incident getOrDefault ["title", ""]];
    _list lbSetData [_row, _incident getOrDefault ["id", ""]];
    if ((_incident getOrDefault ["id", ""]) isEqualTo _selectedId) then {
        _selectedIndex = _row;
    };
} forEach GVAR(dispatchIncidents);
if (GVAR(dispatchHasOlder)) then {
    private _olderRow = _list lbAdd LLSTRING(Dispatch_LoadOlder);
    _list lbSetData [_olderRow, ROW_LOAD_OLDER];
    _list lbSetColor [_olderRow, [0.45, 0.75, 1, 1]];
};

if (_selectedIndex < 0 && {GVAR(dispatchIncidents) isNotEqualTo []}) then {
    _selectedIndex = 0;
    _selectedId = _list lbData _selectedIndex;
    GVAR(selectedDispatchIncident) = _selectedId;
};
if (_selectedIndex >= 0) then {
    _list lbSetCurSel _selectedIndex;
    [_list, _selectedIndex] call FUNC(selectDispatchIncident);
} else {
    GVAR(selectedDispatchIncident) = "";
    (_display displayCtrl IDC_TABLET_DISPATCH_TITLE) ctrlSetText LLSTRING(Dispatch_NoSelection);
    (_display displayCtrl IDC_TABLET_DISPATCH_DESCRIPTION) ctrlSetText "";
    (_display displayCtrl IDC_TABLET_DISPATCH_STATUS) ctrlSetText "";
    (_display displayCtrl IDC_TABLET_DISPATCH_LOCATION) ctrlSetText "";
    (_display displayCtrl IDC_TABLET_DISPATCH_ASSIGNED) ctrlSetText "";
    (_display displayCtrl IDC_TABLET_DISPATCH_RESPONDERS) ctrlSetText "";
};

private _roster = _display displayCtrl IDC_TABLET_DISPATCH_ROSTER;
private _previousPersonId = if (lbCurSel _roster >= 0) then {_roster lbData (lbCurSel _roster)} else {""};
lbClear _roster;
{
    private _roleLabel = if ((_x getOrDefault ["role", "police"]) isEqualTo "ems") then {
        LLSTRING(Dispatch_RoleEMS)
    } else {
        LLSTRING(Dispatch_RolePolice)
    };
    private _rosterIndex = _roster lbAdd format ["[%1] %2", _roleLabel, _x getOrDefault ["name", ""]];
    _roster lbSetData [_rosterIndex, _x getOrDefault ["id", ""]];
    if ((_x getOrDefault ["id", ""]) isEqualTo _previousPersonId) then {
        _roster lbSetCurSel _rosterIndex;
    };
} forEach GVAR(dispatchRoster);
if (lbCurSel _roster < 0 && {lbSize _roster > 0}) then {
    _roster lbSetCurSel 0;
};

private _isPolice = [player] call EFUNC(common,isPolice);
private _isEMS = [player] call EFUNC(common,isEMS);
private _isDispatcher = [player] call EFUNC(database,isDispatcher);
private _isDispatchTab = GVAR(currentTab) == 3;
(_display displayCtrl IDC_TABLET_DISPATCH_CREATE) ctrlShow (_isDispatchTab && {_isPolice || _isDispatcher});
(_display displayCtrl IDC_TABLET_DISPATCH_REFRESH) ctrlShow _isDispatchTab;
(_display displayCtrl IDC_TABLET_DISPATCH_ASSIGN) ctrlShow _isDispatcher;
_roster ctrlShow _isDispatcher;
(_display displayCtrl IDC_TABLET_DISPATCH_JOIN) ctrlShow (_isPolice || _isEMS);
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE) ctrlShow _isPolice;
(_display displayCtrl IDC_TABLET_DISPATCH_REQUEST_EMS) ctrlShow (_isDispatcher || _isPolice);
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE_EMS) ctrlShow _isEMS;
