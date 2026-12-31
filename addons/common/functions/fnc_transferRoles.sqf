#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves police and EMS roles from a corpse to the respawned unit.
 *
 * Arguments:
 * 0: New unit <OBJECT>
 * 1: Old unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_newUnit", objNull, [objNull]],
    ["_oldUnit", objNull, [objNull]]
];
if (!isServer || {isNull _newUnit} || {_newUnit isEqualTo _oldUnit}) exitWith {};

if ([_oldUnit] call FUNC(isPolice)) then {
    [_oldUnit, false] call FUNC(setPolice);
    [_newUnit, true] call FUNC(setPolice);
};
if ([_oldUnit] call FUNC(isEMS)) then {
    [_oldUnit, false] call FUNC(setEMS);
    [_newUnit, true] call FUNC(setEMS);
};
