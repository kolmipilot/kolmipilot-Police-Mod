#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Closes the dispatch incident creation modal.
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
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_BG) ctrlShow false;
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_GROUP) ctrlShow false;
(_display displayCtrl IDC_TABLET_DISPATCH_GROUP) ctrlShow (GVAR(currentTab) == 3);
ctrlSetFocus (_display displayCtrl IDC_TABLET_DISPATCH_REFRESH);
