#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Generates 1..10 random route positions from Civilian Location Point modules (with area fallback).
 *
 * Arguments:
 * 0: Spawner state <HASHMAP>
 * 1: Current group position <ARRAY>
 * 2: Is vehicle group <BOOL>
 *
 * Return Value:
 * Array of ATL/2D positions <ARRAY>
 *
 * Public: No
 */

params [
    ["_spawner", createHashMap, [createHashMap]],
    ["_startPos", [0, 0, 0], [[]]],
    ["_isVehicle", false, [true]]
];

private _waypointCount = ((_spawner getOrDefault ["waypointCount", 3]) max 1) min 10;
private _targetPoints = _spawner getOrDefault ["targetPoints", []];
private _waypointPoints = _spawner getOrDefault ["waypointPoints", []];
private _route = [];
private _prevPos = _startPos;

if (_targetPoints isEqualTo [] && {_waypointPoints isEqualTo []}) exitWith {
    private _roads = _spawner getOrDefault ["roads", []];
    private _randomArea = _spawner get "randomArea";

    for "_i" from 1 to _waypointCount do {
        private _chosen = [];
        if (_isVehicle && {_roads isNotEqualTo []}) then {
            for "_try" from 1 to 6 do {
                private _roadPos = getPosATL (selectRandom _roads);
                if ((_roadPos distance2D _prevPos) > 15 || {_try == 6}) exitWith {
                    _chosen = _roadPos;
                };
            };
        } else {
            for "_try" from 1 to 6 do {
                private _candidate = [[_randomArea]] call BIS_fnc_randomPos;
                if (_candidate isNotEqualTo [0, 0] && {!surfaceIsWater _candidate} && {(_candidate distance2D _prevPos) > 15 || {_try == 6}}) exitWith {
                    _chosen = _candidate;
                };
            };
        };
        if (_chosen isNotEqualTo []) then {
            _route pushBack _chosen;
            _prevPos = _chosen;
        };
    };

    _route
};

private _effectiveWaypoints = [_waypointPoints, _targetPoints] select (_waypointPoints isEqualTo []);
private _effectiveTargets = [_targetPoints, _waypointPoints] select (_targetPoints isEqualTo []);

for "_i" from 0 to (_waypointCount - 1) do {
    private _isLast = _i == (_waypointCount - 1);
    private _pool = [_effectiveWaypoints, _effectiveTargets] select _isLast;
    private _candidates = _pool select {(_x distance2D _prevPos) > 10};
    if (_candidates isEqualTo []) then {
        _candidates = _pool;
    };

    private _chosen = selectRandom _candidates;
    _route pushBack _chosen;
    _prevPos = _chosen;
};

_route
