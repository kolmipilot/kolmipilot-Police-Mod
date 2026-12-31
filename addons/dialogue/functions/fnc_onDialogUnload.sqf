#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Tells the server that the officer closed the conversation window.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

uiNamespace setVariable [QGVAR(display), displayNull];
if (GVAR(sessionId) < 0) exitWith {};
[QGVAR(close), [player, GVAR(sessionId)]] call EFUNC(common,sendServerRequest);
GVAR(sessionId) = -1;
