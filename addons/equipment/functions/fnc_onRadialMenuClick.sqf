#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Equips the weapon of the clicked segment.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 * 1: Mouse button <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_display", "_button"];
if (_button != 0) exitWith {};

[_display] call FUNC(updateRadialSelection);
private _segment = _display getVariable [QGVAR(selectedSegment), -1];
if (_segment >= 0) then { [_segment] call FUNC(selectRadialWeapon) };
