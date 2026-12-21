#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Closes the prison confirmation modal.
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};

(_display displayCtrl IDC_TABLET_MODAL_PRISON_BG) ctrlShow false;
(_display displayCtrl IDC_TABLET_MODAL_PRISON_GROUP) ctrlShow false;
(_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow (
    GVAR(currentTab) != 2 && GVAR(currentRecordId) isNotEqualTo ""
);
GVAR(prisonTargetRecordId) = "";
