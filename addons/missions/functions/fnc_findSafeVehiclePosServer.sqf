#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Finds a clear road position and heading near a spawn point origin
 *              so vehicle-based missions do not spawn inside courtyards or on top of other vehicles.
 *
 * Arguments:
 * 0: Origin position (ATL) <ARRAY>
 * 1: Fallback direction in degrees <NUMBER> (Default: 0)
 * 2: Road search radius in meters <NUMBER> (Default: DEFAULT_ROAD_SEARCH_RADIUS)
 * 3: Vehicle clearance radius in meters <NUMBER> (Default: 6)
 *
 * Return Value:
 * [_posATL, _dir, _road] if a clear road segment is found, otherwise [] <ARRAY>
 *
 * Public: No
 */

params [
    ["_origin", [0, 0, 0], [[]]],
    ["_defaultDir", 0, [0]],
    ["_searchRadius", DEFAULT_ROAD_SEARCH_RADIUS, [0]],
    ["_clearanceRadius", 6, [0]]
];

private _roads = _origin nearRoads (_searchRadius max 5);
if (_roads isEqualTo []) exitWith { [] };

_roads = _roads call BIS_fnc_arrayShuffle;

private _result = [];
{
    private _roadPos = getPosATL _x;
    if ((nearestObjects [_roadPos, ["AllVehicles"], _clearanceRadius max 2]) isEqualTo []) then {
        private _dir = _defaultDir;
        private _connected = roadsConnectedTo _x;
        if (_connected isNotEqualTo []) then {
            _dir = _x getDir (_connected select 0);
        };
        _result = [[_roadPos select 0, _roadPos select 1, 0], _dir, _x];
        break;
    };
} forEach _roads;

_result
