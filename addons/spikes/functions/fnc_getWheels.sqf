#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lists the wheels of a vehicle with their position in model space.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * Wheels [[hitPoint, position]] <ARRAY>
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];
(getAllHitPointsDamage _vehicle) params [["_hitPoints", []], ["_selections", []]];

private _wheels = [];
{
    private _name = toLowerANSI _x;
    if ("wheel" in _name || {"kol" in _name}) then {
        _wheels pushBack [_x, _vehicle selectionPosition (_selections select _forEachIndex)];
    };
} forEach _hitPoints;

// Unused hit points have no position. Without any position the middle of the vehicle is used.
private _placed = _wheels select { (_x select 1) isNotEqualTo [0, 0, 0] };
[_placed, _wheels] select (_placed isEqualTo [])
