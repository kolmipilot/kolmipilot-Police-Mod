#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates two people who stand face to face at a safe place.
 *
 * Arguments:
 * 0: Spawn point <HASHMAP>
 * 1: Civilian classes <ARRAY>
 * 2: Distance between them <NUMBER>
 *
 * Return Value:
 * Two units, or empty array <ARRAY>
 *
 * Public: No
 */

params ["_spawnPoint", "_classes", ["_distance", 1.6, [0]]];
private _position = [
    _spawnPoint getOrDefault ["pos", [0, 0, 0]],
    _spawnPoint getOrDefault ["jitterRadius", 0]
] call FUNC(findSafeFootPosServer);
private _direction = random 360;

private _first = [selectRandom _classes, _position, _direction] call FUNC(createUnitServer);
private _second = [selectRandom _classes, _position getPos [_distance, _direction], _direction + 180] call FUNC(createUnitServer);
if (isNull _first || {isNull _second}) exitWith {
    [[_first, _second], [group _first, group _second]] call FUNC(deleteEntitiesServer);
    []
};
{
    group _x setBehaviour "SAFE";
    doStop _x;
} forEach [_first, _second];
_first doWatch _second;
_second doWatch _first;
[_first, _second]
