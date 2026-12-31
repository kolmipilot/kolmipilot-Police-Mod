#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies tyre damage on the machine that owns the vehicle.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Wheel hit points and damage [[hitPoint, damage]] <ARRAY>
 *
 * Return Value:
 * None
 */

params [["_vehicle", objNull, [objNull]], ["_damages", [], [[]]]];
if (isNull _vehicle || {!alive _vehicle}) exitWith { TRACE_1("Vehicle invalid or dead",_vehicle); };

{
    _x params ["_hitPoint", "_damage"];
    if (_vehicle getHitPointDamage _hitPoint < _damage) then {
        _vehicle setHitPointDamage [_hitPoint, _damage, true];
    };
} forEach _damages;
