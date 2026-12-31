#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Decides the damage of each tyre that touched the spikes.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Touched hit points <ARRAY>
 * 2: All wheels [[hitPoint, position]] <ARRAY>
 *
 * Return Value:
 * Damage [[hitPoint, damage]] <ARRAY>
 *
 * Public: No
 */

params ["", "_hitWheels", "_wheels"];
private _targets = [_hitWheels, _wheels apply { _x select 0 }] select GVAR(punctureAllWheels);
private _damages = [];
{
    if (random 100 >= GVAR(tyreResistChance)) then {
        _damages pushBack [_x, 1];
    } else {
        // Half of the resisting tyres are damaged but keep the air.
        if (random 1 < 0.5) then { _damages pushBack [_x, 0.4 + random 0.3] };
    };
} forEach _targets;
_damages
