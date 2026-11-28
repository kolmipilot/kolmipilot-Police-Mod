#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Checks whether a unit is an authorized EMS / paramedic.
 *
 * Arguments:
 * 0: Unit to check <OBJECT>
 *
 * Return Value:
 * Whether unit is EMS <BOOL>
 *
 * Example:
 * private _isParamedic = [player] call kolmip_common_fnc_isEMS;
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith { false };

if (isServer) exitWith {
    _unit in (missionNamespace getVariable [QGVAR(emsUnits), []])
};

_unit getVariable [QGVAR(isEMS), false]
