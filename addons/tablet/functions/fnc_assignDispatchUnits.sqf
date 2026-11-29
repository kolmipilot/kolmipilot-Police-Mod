#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Assigns the selected police unit to the selected incident.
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
if (isNull _display || {GVAR(selectedDispatchIncident) isEqualTo ""}) exitWith {};
private _roster = _display displayCtrl IDC_TABLET_DISPATCH_ROSTER;
private _selected = lbCurSel _roster;
if (_selected < 0) exitWith {
    [LLSTRING(Dispatch_SelectUnit), "error"] call FUNC(setStatus);
};
private _personId = _roster lbData _selected;
[
    QGVAR(dispatchRequestServer),
    [clientOwner, player, "assign", [GVAR(selectedDispatchIncident), [_personId]]]
] call CBA_fnc_serverEvent;
[LLSTRING(Dispatch_AssignmentSent), "info"] call FUNC(setStatus);
