#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Sets the incident form coordinates to the player's current map position.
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
private _position = getPosATL player;
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_X) ctrlSetText str (round (_position select 0));
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_Y) ctrlSetText str (round (_position select 1));
