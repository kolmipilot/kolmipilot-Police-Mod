#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Sends the clicked answer to the server.
 *
 * Arguments:
 * 0: Button <CONTROL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_button"];
private _index = ctrlIDC _button - IDC_DIALOGUE_CHOICE;
private _choice = (uiNamespace getVariable [QGVAR(choices), []]) param [_index, []];
if (_choice isEqualTo []) exitWith {};

// Buttons stay disabled until the server answers, so one click cannot count twice.
private _display = ctrlParent _button;
for "_i" from 0 to (MAX_CHOICES - 1) do {
    (_display displayCtrl (IDC_DIALOGUE_CHOICE + _i)) ctrlEnable false;
};
[QGVAR(choose), [player, GVAR(sessionId), _choice select 0]] call EFUNC(common,sendServerRequest);
