#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Function to make unit a mele unit attacking with fists.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Target <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [civ1, cop1] call kolmip_interactions_fnc_attackMeleFists;
 *
 * Public: No
 */
params [
    ["_unit", objNull, [objNull]],
    ["_target", objNull, [objNull]]
];
if (isNull _unit || {!alive _unit} || {!local _unit} || {isPlayer _unit} || {isNull _target} || {!alive _target}) exitWith {};

_unit doTarget _target;
_unit call FUNC(aiMeleFists);
