#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Closes the conversation window.
 *
 * Arguments:
 * 0: Session ID <NUMBER>
 * 1: Message key, can be empty <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_sessionId", ["_message", ""]];
if (_message isNotEqualTo "") then {
    [localize _message, 3, player, 14] call ace_common_fnc_displayTextStructured;
};
if (_sessionId != GVAR(sessionId)) exitWith {};
GVAR(sessionId) = -1;
private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (!isNull _display) then { _display closeDisplay 2 };
