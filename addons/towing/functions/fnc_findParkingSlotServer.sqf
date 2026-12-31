#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds a free place in one of the police car parks.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * [position, direction], empty when nothing is free <ARRAY>
 *
 * Public: No
 */

params ["_vehicle"];
private _slot = [];
{
    _x params ["_center", "_direction", "_radius"];
    private _position = _center findEmptyPosition [0, _radius, typeOf _vehicle];
    if (_position isNotEqualTo []) exitWith { _slot = [_position, _direction] };
} forEach GVAR(impounds);
_slot
