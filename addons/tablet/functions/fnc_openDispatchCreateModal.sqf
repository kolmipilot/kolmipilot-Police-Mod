#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Opens the incident creation modal for a police officer or dispatcher.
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
if (isNull _display) exitWith {};
(_display displayCtrl IDC_TABLET_DISPATCH_GROUP) ctrlShow false;
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_BG) ctrlShow true;
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_GROUP) ctrlShow true;
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_TITLE) ctrlSetText "";
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_DESC) ctrlSetText "";
call FUNC(setDispatchLocation);
ctrlSetFocus (_display displayCtrl IDC_TABLET_MODAL_DISPATCH_TITLE);
