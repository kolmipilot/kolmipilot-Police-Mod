#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Function to make unit a pistol unit attacking with a pistol.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Target <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [civ1, cop1] call kolmip_interactions_fnc_attackPistol;
 *
 * Public: No
 */
params [
    ["_unit", objNull, [objNull]],
    ["_target", objNull, [objNull]]
];
if (isNull _unit || {!alive _unit} || {!local _unit} || {isPlayer _unit} || {isNull _target} || {!alive _target}) exitWith {};

[_unit, 3] call FUNC(addRandomPistol);
_unit doTarget _target;
_unit doFire _target;
