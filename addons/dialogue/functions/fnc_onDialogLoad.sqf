#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Stores the opened window and hides the unused buttons.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_display"];
uiNamespace setVariable [QGVAR(display), _display];
for "_i" from 0 to (MAX_CHOICES - 1) do {
    (_display displayCtrl (IDC_DIALOGUE_CHOICE + _i)) ctrlShow false;
};
