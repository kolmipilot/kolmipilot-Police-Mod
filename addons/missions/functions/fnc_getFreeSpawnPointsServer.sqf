#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns registered spawn points that are unoccupied, off cooldown,
 *              at least minPlayerDistance away from all alive human players,
 *              and optionally match required location categories and road checks.
 *
 * Arguments:
 * 0: Required location category tags (empty array matches any configured point) <ARRAY> (Default: [])
 * 1: Require a nearby road segment <BOOL> (Default: false)
 * 2: Minimum distance from any player in meters (< 0 uses CBA setting) <NUMBER> (Default: -1)
 *
 * Return Value:
 * Available spawn point hashmaps <ARRAY>
 *
 * Public: No
 */

if (!isServer || {isNil QGVAR(spawnPoints)}) exitWith { [] };

params [
    ["_requiredCategories", [], [[]]],
    ["_requiresRoad", false, [true]],
    ["_minPlayerDistance", -1, [0]]
];

private _minDist = if (_minPlayerDistance < 0) then {
    (missionNamespace getVariable [QGVAR(minPlayerDistance), 150]) max 0
} else {
    _minPlayerDistance max 0
};
private _minDistSqr = _minDist * _minDist;

private _players = allPlayers select {
    !isNull _x
    && {alive _x}
    && {!(_x isKindOf "HeadlessClient_F")}
    && {!(_x isKindOf "VirtualMan_F")}
};
if (!isMultiplayer && {_players isEqualTo []} && {!isNull player} && {alive player}) then {
    _players = [player];
};

private _now = CBA_missionTime;
private _filterCategories = _requiredCategories isNotEqualTo [];
private _freePoints = [];

{
    private _point = _y;

    // Skip occupied points
    if ((_point getOrDefault ["occupiedBy", ""]) isNotEqualTo "") then { continue };

    // Skip points still on cooldown
    private _lastUsed = _point getOrDefault ["lastUsed", -1];
    private _cooldown = _point getOrDefault ["cooldown", 0];
    if (_lastUsed >= 0 && {_now < (_lastUsed + _cooldown)}) then { continue };

    // Road requirement: skip invalid courtyard placements or non-road points when mission requires a road
    private _pointRequiresRoad = _point getOrDefault ["requiresRoad", false];
    private _hasNearbyRoad = _point getOrDefault ["hasNearbyRoad", false];
    if ((_requiresRoad || _pointRequiresRoad) && {!_hasNearbyRoad}) then { continue };

    // Category filtering (points with neither AnyLocation nor categories never match)
    private _anyLocation = _point getOrDefault ["anyLocation", false];
    private _pointCategories = _point getOrDefault ["categories", []];
    if (!_anyLocation && {_pointCategories isEqualTo []}) then { continue };
    if (_filterCategories && {!_anyLocation} && {(_pointCategories arrayIntersect _requiredCategories) isEqualTo []}) then { continue };

    // Minimum distance from any alive human player
    if (_minDistSqr > 0 && {_players isNotEqualTo []}) then {
        private _pointPos = _point getOrDefault ["pos", [0, 0, 0]];
        if ((_players findIf {(_x distanceSqr _pointPos) < _minDistSqr}) != -1) then { continue };
    };

    _freePoints pushBack _point;
} forEach GVAR(spawnPoints);

_freePoints
