#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Makes a local AI unit exit its vehicle and surrender to police.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!alive _unit} || {!local _unit} || {isPlayer _unit}) exitWith {};
if (_unit getVariable [QGVAR(surrenderedForPolice), false]) exitWith {};

if (!isNull objectParent _unit) then {
    moveOut _unit;
    unassignVehicle _unit;
};

_unit setVariable [QGVAR(escapeActive), false, true];
_unit setVariable [QGVAR(stoppedForPolice), true, true];
_unit setVariable [QGVAR(surrenderedForPolice), true, true];
doStop _unit;
_unit setSpeedMode "LIMITED";
_unit setBehaviour "CARELESS";

if (!isNil "CQB_Interactions_Fnc_ForceSurrender") then {
    [_unit] spawn CQB_Interactions_Fnc_ForceSurrender;
} else {
    if (!isNil "ace_captives_fnc_setSurrendered") then {
        ["ace_captives_setSurrendered", [_unit, true], _unit] call CBA_fnc_targetEvent;
    };
};
