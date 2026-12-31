#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Registers a police car park for towed vehicles.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized units <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_logic", objNull, [objNull]], "", ["_activated", true, [true]]];
if (!isServer || {isNull _logic} || {!_activated}) exitWith {};
private _radius = _logic getVariable ["Radius", 25];
if !(_radius isEqualType 0) then { _radius = 25 };
GVAR(impounds) pushBack [getPosATL _logic, getDir _logic, _radius max 5 min 200];
