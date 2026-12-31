#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds the wheels that rolled over a spike strip since the last check.
 *
 * Arguments:
 * 0: Spike strip <OBJECT>
 * 1: Track [vehicle, wheels, last positions] <ARRAY>
 *
 * Return Value:
 * Hit points of the wheels <ARRAY>
 *
 * Public: No
 */

params ["_spike", "_track"];
_track params ["_vehicle", "_wheels", "_lastPositions"];

// Positions relative to the strip: X runs along it, Y across it.
private _positions = _wheels apply { _spike worldToModel (_vehicle modelToWorld (_x select 1)) };
_track set [2, _positions];
if (_lastPositions isEqualTo [] || {abs speed _vehicle < 0.5}) exitWith { [] };

private _crossed = [];
{
    _x params ["_x1", "_y1", "_z1"];
    (_lastPositions select _forEachIndex) params ["_x0", "_y0"];
    if (_y0 * _y1 <= 0 && {_y0 != _y1} && {abs _z1 < HIT_HEIGHT}) then {
        // Fast vehicles move more than a metre between two checks.
        private _crossing = _x0 + (_x1 - _x0) * (_y0 / (_y0 - _y1));
        if (abs _crossing < STRIP_REACH) then {
            _crossed pushBack (_wheels select _forEachIndex select 0);
        };
    };
} forEach _positions;
_crossed
