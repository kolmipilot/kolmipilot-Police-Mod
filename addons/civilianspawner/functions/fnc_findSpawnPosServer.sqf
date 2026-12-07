#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Finds a safe spawn position and direction inside a civilian spawner's area, respecting minimum player distance.
 *
 * Arguments:
 * 0: Spawner state <HASHMAP>
 * 1: Is vehicle spawn <BOOL>
 * 2: Entity classname <STRING>
 *
 * Return Value:
 * [Position ATL/2D, Direction], or [] if no position respects MinPlayerSpawnDistance <ARRAY>
 *
 * Public: No
 */

params [
    ["_spawner", createHashMap, [createHashMap]],
    ["_isVehicle", false, [true]],
    ["_className", "", [""]]
];

private _inAreaArray = _spawner get "inArea";
private _randomArea = _spawner get "randomArea";
private _center = _inAreaArray select 0;
private _minPlayerDist = (_spawner getOrDefault ["minPlayerDist", 100]) max 0;
private _players = if (_minPlayerDist > 0) then {call FUNC(getHumanPlayersServer)} else {[]};

private _fnc_isFarFromPlayers = {
    params ["_pos", "_players", "_minDist"];
    _minDist <= 0 || {(_players findIf {(_x distance2D _pos) < _minDist}) == -1}
};

if (_isVehicle) exitWith {
    private _roads = _spawner getOrDefault ["roads", []];
    private _foundPos = [];
    private _foundDir = random 360;

    if (_roads isNotEqualTo []) then {
        private _attempts = (count _roads) min 15;
        for "_i" from 1 to _attempts do {
            private _road = selectRandom _roads;
            private _roadPos = getPosATL _road;
            if (
                (_roadPos nearEntities [["LandVehicle", "CAManBase"], 8]) isEqualTo []
                && {[_roadPos, _players, _minPlayerDist] call _fnc_isFarFromPlayers}
            ) exitWith {
                _foundPos = _roadPos;
                private _connected = roadsConnectedTo _road;
                if (_connected isNotEqualTo []) then {
                    _foundDir = _road getDir (_connected select 0);
                };
            };
        };
    };

    if (_foundPos isEqualTo []) then {
        for "_i" from 1 to 10 do {
            private _candidate = [[_randomArea]] call BIS_fnc_randomPos;
            if (_candidate isNotEqualTo [0, 0] && {!surfaceIsWater _candidate}) then {
                private _emptyPos = _candidate findEmptyPosition [0, 25, _className];
                if (
                    _emptyPos isNotEqualTo []
                    && {_emptyPos inArea _inAreaArray}
                    && {!surfaceIsWater _emptyPos}
                    && {[_emptyPos, _players, _minPlayerDist] call _fnc_isFarFromPlayers}
                ) exitWith {
                    _foundPos = _emptyPos;
                };
            };
        };
    };

    if (_foundPos isEqualTo []) then {
        if (_minPlayerDist > 0) exitWith {};
        private _fallback = _center findEmptyPosition [0, 35, _className];
        _foundPos = [_center, _fallback] select (_fallback isNotEqualTo []);
    };

    if (_foundPos isEqualTo []) exitWith {[]};
    [_foundPos, _foundDir]
};

private _foundPos = [];
for "_i" from 1 to 15 do {
    private _candidate = [[_randomArea]] call BIS_fnc_randomPos;
    if (_candidate isNotEqualTo [0, 0] && {!surfaceIsWater _candidate}) then {
        private _emptyPos = _candidate findEmptyPosition [0, 15, _className];
        if (
            _emptyPos isNotEqualTo []
            && {_emptyPos inArea _inAreaArray}
            && {!surfaceIsWater _emptyPos}
            && {[_emptyPos, _players, _minPlayerDist] call _fnc_isFarFromPlayers}
        ) exitWith {
            _foundPos = _emptyPos;
        };
    };
};

if (_foundPos isEqualTo []) then {
    if (_minPlayerDist > 0) exitWith {};
    private _fallback = _center findEmptyPosition [0, 25, _className];
    _foundPos = [_center, _fallback] select (_fallback isNotEqualTo []);
};

if (_foundPos isEqualTo []) exitWith {[]};
[_foundPos, random 360]
