#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates a fast driver on a large road loop.
 *
 * Arguments:
 * 0: Spawn point <HASHMAP>
 * 1: Mission definition <HASHMAP>
 * 2: Class pools <HASHMAP>
 *
 * Return Value:
 * Spawn result, empty on failure <HASHMAP>
 *
 * Public: No
 */

params ["_spawnPoint", "", "_classPools"];

private _created = [_spawnPoint, _classPools getOrDefault ["fastVehicles", []]] call FUNC(createVehicleServer);
if (_created isEqualTo []) exitWith { createHashMap };
_created params ["_vehicle"];

private _driver = [selectRandom (_classPools get "civilians"), getPosATL _vehicle] call FUNC(createUnitServer);
_driver moveInDriver _vehicle;
private _group = group _driver;

// Roads in a ring around the start form the loop.
private _center = getPosATL _vehicle;
private _startAngle = random 360;
private _positions = [];
{
    // Near the coast or in empty terrain a smaller ring is tried.
    if (count _positions >= 3) then { break };
    private _distance = _x;
    for "_i" from 0 to 7 do {
        private _point = _center getPos [_distance + random 200, _startAngle + _i * 45];
        private _road = [_point, 200] call BIS_fnc_nearestRoad;
        if (!isNull _road) then {
            _positions pushBackUnique (getPosATL _road);
        };
    };
} forEach [600, 400, 200];

if (isNull _driver || {driver _vehicle isNotEqualTo _driver} || {count _positions < 3}) exitWith {
    [[_driver, _vehicle], [_group]] call FUNC(deleteEntitiesServer);
    createHashMap
};

[_driver, 2 + floor random 5, "reckless_driving", true] call FUNC(configureSuspectServer);
_group setCombatMode "BLUE";
_driver setSkill ["courage", 1];
[_group, _positions, "FULL", "CARELESS"] call FUNC(setLoopRouteServer);

createHashMapFromArray [
    ["objects", [_vehicle, _driver]],
    ["groups", [_group]],
    ["pos", _center],
    ["data", createHashMapFromArray [["vehicle", _vehicle], ["driver", _driver]]]
]
