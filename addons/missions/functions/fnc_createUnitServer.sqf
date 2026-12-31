#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates one mission unit in a group of the requested side.
 *
 * Arguments:
 * 0: Class name <STRING>
 * 1: Position ATL <ARRAY>
 * 2: Direction <NUMBER>
 * 3: Side or existing group <SIDE, GROUP> (Default: civilian)
 *
 * Return Value:
 * Unit or objNull <OBJECT>
 *
 * Public: No
 */

params [
    ["_className", "", [""]],
    ["_position", [0, 0, 0], [[]]],
    ["_direction", 0, [0]],
    ["_sideOrGroup", civilian, [civilian, grpNull]]
];
private _group = if (_sideOrGroup isEqualType grpNull) then { _sideOrGroup } else { createGroup [_sideOrGroup, true] };
if (isNull _group) exitWith {
    diag_log "[kolmip] Mission unit was not created because the group limit is reached.";
    objNull
};

private _unit = _group createUnit [_className, _position, [], 0, "NONE"];
if (isNull _unit) exitWith { objNull };

// createUnit keeps the side of the class until the unit joins the group again.
[_unit] joinSilent _group;
_unit setPosATL _position;
_unit setDir _direction;
_unit
