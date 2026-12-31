#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates a firefight between two gangs. They cannot be hurt and do not move until the police arrive.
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

// The scenario needs sides that are hostile to each other in this mission.
if (east getFriend resistance >= 0.6 || {resistance getFriend east >= 0.6}) exitWith {
    ["Gang shooting skipped: OPFOR and Independent are friendly in this mission"] call FUNC(log);
    createHashMap
};

private _center = [
    _spawnPoint getOrDefault ["pos", [0, 0, 0]],
    _spawnPoint getOrDefault ["jitterRadius", 0]
] call FUNC(findSafeFootPosServer);
private _axis = random 360;

private _units = [];
private _groups = [];
{
    private _group = createGroup [_x, true];
    private _base = _center getPos [12, _axis + _forEachIndex * 180];
    _groups pushBack _group;
    for "_i" from 0 to floor random 2 do {
        private _position = [_base getPos [_i * 3, _axis + 90], 3] call FUNC(findSafeFootPosServer);
        private _unit = [selectRandom (_classPools get "civilians"), _position, _axis + 180 + _forEachIndex * 180, _group] call FUNC(createUnitServer);
        if (!isNull _unit) then {
            _units pushBack _unit;
            _unit allowDamage false;
            _unit disableAI "PATH";
            private _pistol = [_unit, 2 + floor random 2] call EFUNC(interactions,addRandomPistol);
            _unit setVariable [QGVAR(magazine), _pistol select 1];
            [_unit, 8 + floor random 3, "gang_shooting", true] call FUNC(configureSuspectServer);
        };
    };
    _group setBehaviour "COMBAT";
    _group setCombatMode "RED";
} forEach [east, resistance];

if (_groups findIf { units _x isEqualTo [] } != -1) exitWith {
    [_units, _groups] call FUNC(deleteEntitiesServer);
    createHashMap
};
{
    private _unit = _x;
    { if (side group _x isNotEqualTo side group _unit) then { _unit reveal [_x, 4] } } forEach _units;
} forEach _units;

private _objects = +_units;
if (random 1 < 0.5) then {
    private _created = [_spawnPoint, (_classPools get "vehicles") + ["ivory_challenger"], true] call FUNC(createVehicleServer);
    if (_created isNotEqualTo []) then { _objects pushBack (_created select 0) };
};

createHashMapFromArray [
    ["objects", _objects],
    ["groups", _groups],
    ["pos", _center]
]
