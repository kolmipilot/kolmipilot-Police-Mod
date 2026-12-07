#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers an invisible civilian target point and/or waypoint module on the server.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized objects <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_synchronizedObjects", [], [[]]],
    ["_activated", false, [true]]
];
if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _pointType = ((round (_logic getVariable ["PointType", 2])) max 0) min 2;
if (isNil QGVAR(points)) then {
    GVAR(points) = [];
};

private _existingIndex = GVAR(points) findIf {(_x select 0) isEqualTo _logic};
private _entry = [_logic, getPosATL _logic, _pointType];
if (_existingIndex >= 0) then {
    GVAR(points) set [_existingIndex, _entry];
} else {
    GVAR(points) pushBack _entry;
};
