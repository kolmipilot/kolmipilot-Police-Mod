#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Sets the EMS / paramedic status of a unit.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Is EMS <BOOL> (Default: true)
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, true] call kolmip_common_fnc_setEMS;
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_isEMS", true, [true]]
];

if (!isServer || {isNull _unit}) exitWith {};

private _emsUnits = missionNamespace getVariable [QGVAR(emsUnits), []];
if (_isEMS) then {
    _emsUnits pushBackUnique _unit;
} else {
    _emsUnits = _emsUnits - [_unit];
};
missionNamespace setVariable [QGVAR(emsUnits), _emsUnits];
_unit setVariable [QGVAR(isEMS), _isEMS, true];
