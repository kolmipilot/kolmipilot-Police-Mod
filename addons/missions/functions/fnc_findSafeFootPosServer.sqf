#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Finds a safe on-foot ATL position near a spawn point origin, respecting
 *              optional jitter radius and avoiding buildings, water, and steep slopes.
 *
 * Arguments:
 * 0: Origin position (ATL) <ARRAY>
 * 1: Maximum jitter radius in meters <NUMBER> (Default: 0)
 * 2: Minimum object clearance distance in meters <NUMBER> (Default: 2)
 * 3: Maximum terrain gradient <NUMBER> (Default: 0.5)
 *
 * Return Value:
 * Safe ATL position [x, y, 0] <ARRAY>
 *
 * Public: No
 */

params [
    ["_origin", [0, 0, 0], [[]]],
    ["_jitterRadius", 0, [0]],
    ["_objectDist", 2, [0]],
    ["_maxGradient", 0.5, [0]]
];

private _searchRadius = (_jitterRadius max 0) max 1;
private _safePos = [
    _origin,
    0,
    _searchRadius,
    _objectDist max 0,
    0,
    _maxGradient max 0.1,
    0,
    [],
    [_origin, _origin]
] call BIS_fnc_findSafePos;

if ((_safePos distance2D _origin) > (_searchRadius + 5)) then {
    _safePos = _origin;
};

[_safePos select 0, _safePos select 1, 0]
