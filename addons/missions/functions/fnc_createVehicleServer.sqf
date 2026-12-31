#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates a mission vehicle on or next to a road.
 *
 * Arguments:
 * 0: Spawn point <HASHMAP>
 * 1: Vehicle classes <ARRAY>
 * 2: Park on the road side <BOOL> (Default: false)
 *
 * Return Value:
 * [vehicle, road object], or empty array when no safe place exists <ARRAY>
 *
 * Public: No
 */

params ["_spawnPoint", "_classes", ["_parked", false, [false]]];

_classes = _classes select { isClass (configFile >> "CfgVehicles" >> _x) };
if (_classes isEqualTo []) exitWith { [] };

private _place = [
    _spawnPoint getOrDefault ["pos", [0, 0, 0]],
    _spawnPoint getOrDefault ["dir", 0],
    _spawnPoint getOrDefault ["roadRadius", DEFAULT_ROAD_SEARCH_RADIUS]
] call FUNC(findSafeVehiclePosServer);
if (_place isEqualTo []) exitWith { [] };
_place params ["_position", "_direction", "_road"];

if (_parked) then {
    (getRoadInfo _road) params ["", ["_width", 8]];
    _position = _position getPos [(_width / 2) max 3, _direction + 90];
};

private _vehicle = createVehicle [selectRandom _classes, _position, [], 0, "NONE"];
if (isNull _vehicle) exitWith { [] };
_vehicle setDir _direction;
_vehicle setPosATL [_position select 0, _position select 1, 0.1];
[_vehicle, _road]
