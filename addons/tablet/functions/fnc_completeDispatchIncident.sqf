#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Submits the selected incident's required closing reason and/or note.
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
private _reason = ctrlText (_display displayCtrl IDC_TABLET_DISPATCH_REASON);
private _note = ctrlText (_display displayCtrl IDC_TABLET_DISPATCH_NOTE);
private _linkTypeControl = _display displayCtrl IDC_TABLET_DISPATCH_LINK_TYPE;
private _linkTypeIndex = lbCurSel _linkTypeControl;
private _linkType = if (_linkTypeIndex >= 0) then {_linkTypeControl lbData _linkTypeIndex} else {""};
private _linkId = ctrlText (_display displayCtrl IDC_TABLET_DISPATCH_LINK_ID);
if (_reason isEqualTo "" && {_note isEqualTo ""}) exitWith {
    [LLSTRING(Dispatch_ValidationClosing), "error"] call FUNC(setStatus);
};
if ((_linkType isNotEqualTo "" || {_linkId isNotEqualTo ""}) && {_note isEqualTo ""}) exitWith {
    [LLSTRING(Dispatch_ValidationLinkNote), "error"] call FUNC(setStatus);
};
[
    QGVAR(dispatchRequestServer),
    [clientOwner, player, "complete", [GVAR(selectedDispatchIncident), _reason, _note, _linkType, _linkId]]
] call CBA_fnc_serverEvent;
(_display displayCtrl IDC_TABLET_DISPATCH_REASON) ctrlSetText "";
(_display displayCtrl IDC_TABLET_DISPATCH_NOTE) ctrlSetText "";
(_display displayCtrl IDC_TABLET_DISPATCH_LINK_ID) ctrlSetText "";
_linkTypeControl lbSetCurSel 0;
[LLSTRING(Dispatch_CompleteSent), "info"] call FUNC(setStatus);
