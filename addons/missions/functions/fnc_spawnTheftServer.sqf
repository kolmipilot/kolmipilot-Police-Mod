#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates a thief with a bag of stolen items and sometimes a stolen car nearby.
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
private _position = [
    _spawnPoint getOrDefault ["pos", [0, 0, 0]],
    _spawnPoint getOrDefault ["jitterRadius", 0]
] call FUNC(findSafeFootPosServer);

private _thief = [selectRandom (_classPools get "civilians"), _position, random 360] call FUNC(createUnitServer);
if (isNull _thief) exitWith { createHashMap };

// A backpack that is replaced would stay on the ground.
removeBackpackGlobal _thief;
_thief addBackpackGlobal "B_AssaultPack_blk";
private _loot = _classPools getOrDefault ["loot", []];
for "_i" from 1 to (3 + floor random 4) do {
    _thief addItemToBackpack (selectRandom _loot);
};
[_thief, 2 + floor random 6, "theft", true] call FUNC(configureSuspectServer);
[
    group _thief,
    [0, 90, 180, 270] apply { [_position getPos [15 + random 15, _x], 5] call FUNC(findSafeFootPosServer) },
    "LIMITED",
    "SAFE"
] call FUNC(setLoopRouteServer);

private _objects = [_thief];
if (random 1 < 0.5) then {
    private _created = [_spawnPoint, _classPools get "vehicles", true] call FUNC(createVehicleServer);
    if (_created isNotEqualTo []) then {
        private _vehicle = _created select 0;
        _objects pushBack _vehicle;
        [_vehicle, "", LSTRING(Theft_Reason_Vehicle)] call FUNC(registerVehicleServer);
    };
};

createHashMapFromArray [
    ["objects", _objects],
    ["groups", [group _thief]],
    ["pos", _position],
    ["data", createHashMapFromArray [["fleeChance", 0.4]]]
]
