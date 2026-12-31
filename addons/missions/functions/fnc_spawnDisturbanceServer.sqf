#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates an argument between two people. The cause is one of four stories used in the dialogue.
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
private _pair = [_spawnPoint, _classPools get "civilians", 1.3] call FUNC(spawnPairServer);
if (_pair isEqualTo []) exitWith { createHashMap };

private _story = selectRandom ["debt", "parking", "noise", "jealousy"];
{
    // Each side tells its own version.
    private _scenario = format ["disturbance_%1_%2", _story, ["a", "b"] select _forEachIndex];
    [_x, floor random 6, _scenario, false] call FUNC(configureSuspectServer);
} forEach _pair;

createHashMapFromArray [
    ["objects", _pair],
    ["groups", _pair apply { group _x }],
    ["pos", getPosATL (_pair select 0)]
]
