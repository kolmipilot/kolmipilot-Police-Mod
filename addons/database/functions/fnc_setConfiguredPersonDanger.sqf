#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies an optional Eden-configured danger level to a unit.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Danger level, or -1 for automatic <NUMBER>
 *
 * Return Value:
 * Applied <BOOL>
 *
 * Public: No
 */

params [
    ["_unit", objNull, [objNull]],
    ["_dangerLevel", -1, [0]]
];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")} || {_dangerLevel < -1} || {_dangerLevel > 10}) exitWith {
    false
};

if (_dangerLevel < 0) then {
    _unit setVariable [QGVAR(dangerLevel), -1, true];
} else {
    _unit setVariable [QGVAR(dangerLevel), round _dangerLevel, true];
};

true
