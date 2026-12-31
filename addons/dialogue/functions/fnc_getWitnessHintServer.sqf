#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds an active intervention near a witness.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * [direction key, distance], empty when there is nothing to report <ARRAY>
 *
 * Public: No
 */

params ["_person"];
private _best = [];
{
    if ((_y getOrDefault ["state", ""]) isEqualTo "active") then {
        private _center = _y getOrDefault ["center", []];
        if (_center isNotEqualTo [] && {!(_person in (_y getOrDefault ["objects", []]))}) then {
            private _distance = _person distance2D _center;
            if (_distance < WITNESS_RANGE && {_best isEqualTo [] || {_distance < (_best select 0)}}) then { _best = [_distance, _center] };
        };
    };
} forEach (missionNamespace getVariable [QEGVAR(missions,activeMissions), createHashMap]);
if (_best isEqualTo []) exitWith { [] };

private _directions = [
    LSTRING(Direction_N), LSTRING(Direction_NE), LSTRING(Direction_E), LSTRING(Direction_SE),
    LSTRING(Direction_S), LSTRING(Direction_SW), LSTRING(Direction_W), LSTRING(Direction_NW)
];
[_directions select ((round ((_person getDir (_best select 1)) / 45)) mod 8), (round ((_best select 0) / 50) * 50) max 50]
