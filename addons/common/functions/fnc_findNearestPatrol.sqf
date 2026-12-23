#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Finds the nearest eligible police officer (or sorted list of candidates)
 *              by iterating over the server-side policeUnits registry with distanceSqr.
 *              Safely skips dead/excluded entries and prunes null references.
 *              Server-only because GVAR(policeUnits) is authoritative on the server.
 *
 * Arguments:
 * 0: Target position or object <ARRAY|OBJECT>
 * 1: Maximum search radius in meters (<= 0 for unlimited) <NUMBER> (Default: -1)
 * 2: Players only <BOOL> (Default: true)
 * 3: Units to exclude <ARRAY> (Default: [])
 * 4: Return sorted list of all eligible candidates instead of single nearest <BOOL> (Default: false)
 *
 * Return Value:
 * Nearest eligible police unit (objNull if none), or sorted array of units when _returnAll is true <OBJECT|ARRAY>
 *
 * Example:
 * private _unit = [getPosATL _marker, 2000, true, _busyUnits] call kolmip_common_fnc_findNearestPatrol;
 * private _sorted = [getPosATL _marker, -1, true, [], true] call kolmip_common_fnc_findNearestPatrol;
 *
 * Public: Yes
 */

params [
    ["_pos", [], [[], objNull]],
    ["_maxRadius", -1, [0]],
    ["_playersOnly", true, [true]],
    ["_excludedUnits", [], [[]]],
    ["_returnAll", false, [true]]
];

if (!isServer) exitWith {
    if (_returnAll) then { [] } else { objNull }
};

private _targetPos = switch (typeName _pos) do {
    case "OBJECT": {
        if (isNull _pos) then { [] } else { _pos }
    };
    case "ARRAY": {
        if ((count _pos) < 2) then { [] } else { _pos }
    };
    default { [] };
};

if (_targetPos isEqualTo []) exitWith {
    if (_returnAll) then { [] } else { objNull }
};

private _policeUnits = missionNamespace getVariable [QGVAR(policeUnits), []];
if (_policeUnits isEqualTo []) exitWith {
    if (_returnAll) then { [] } else { objNull }
};

private _maxRadiusSqr = if (_maxRadius > 0) then { _maxRadius * _maxRadius } else { -1 };
private _hasNull = false;
private _nearestUnit = objNull;
private _bestDistSqr = -1;
private _candidates = [];

{
    if (isNull _x) then {
        _hasNull = true;
        continue;
    };

    if (!alive _x) then { continue };
    if (_x isKindOf "HeadlessClient_F" || {_x isKindOf "VirtualMan_F"}) then { continue };
    if (_playersOnly && {!(isPlayer _x || {!isMultiplayer && {_x isEqualTo player}})}) then { continue };
    if (_x in _excludedUnits) then { continue };

    private _distSqr = _x distanceSqr _targetPos;
    if (_maxRadiusSqr > 0 && {_distSqr > _maxRadiusSqr}) then { continue };

    if (_returnAll) then {
        _candidates pushBack [_distSqr, _x];
    } else {
        if (_bestDistSqr < 0 || {_distSqr < _bestDistSqr}) then {
            _bestDistSqr = _distSqr;
            _nearestUnit = _x;
        };
    };
} forEach _policeUnits;

if (_hasNull) then {
    missionNamespace setVariable [QGVAR(policeUnits), _policeUnits select {!isNull _x}];
};

if (_returnAll) exitWith {
    _candidates sort true;
    _candidates apply { _x select 1 }
};

_nearestUnit
