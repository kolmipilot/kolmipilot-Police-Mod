#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates a small street deal: two people, bags with a few packages and sometimes a parked car.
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
private _pair = [_spawnPoint, _classPools get "civilians"] call FUNC(spawnPairServer);
if (_pair isEqualTo []) exitWith { createHashMap };

private _drugs = _classPools getOrDefault ["drugs", []];
private _weights = [];
{
    _x params ["_item", "_weight"];
    if (isClass (configFile >> "CfgWeapons" >> _item)) then {
        _weights append [_item, _weight];
    };
} forEach _drugs;

{
    // A backpack that is replaced would stay on the ground.
    removeBackpackGlobal _x;
    _x addBackpackGlobal "B_Messenger_Black_F";
    if (_weights isNotEqualTo []) then {
        // The seller carries more than the buyer.
        for "_i" from 1 to ([2 + floor random 4, floor random 2] select _forEachIndex) do {
            _x addItemToBackpack (selectRandomWeighted _weights);
        };
    };
    [_x, 3 + floor random 5, ["drug_dealing_seller", "drug_dealing_buyer"] select _forEachIndex, true] call FUNC(configureSuspectServer);
} forEach _pair;

private _objects = +_pair;
if (random 1 < 0.5) then {
    private _created = [_spawnPoint, _classPools get "vehicles", true] call FUNC(createVehicleServer);
    if (_created isNotEqualTo []) then {
        _objects pushBack (_created select 0);
    };
};

createHashMapFromArray [
    ["objects", _objects],
    ["groups", _pair apply { group _x }],
    ["pos", getPosATL (_pair select 0)],
    ["data", createHashMapFromArray [["fleeChance", 0.25]]]
]
