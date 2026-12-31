#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Frees a reckless driver who got stuck while nobody is watching.
 *
 * Arguments:
 * 0: Mission ID <STRING>
 * 1: Mission <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["", "_mission"];
private _extra = (_mission get "data") get "extra";
private _vehicle = _extra get "vehicle";
private _driver = _extra get "driver";
if (
    !alive _vehicle
    || {!alive _driver}
    || {driver _vehicle isNotEqualTo _driver}
    || {!canMove _vehicle}
    || {_vehicle getVariable [QEGVAR(interactions,stoppedForPolice), false]}
    || {_driver getVariable [QEGVAR(interactions,escapeActive), false]}
    || {abs speed _vehicle > 5}
) exitWith {
    _extra set ["stuckSince", -1];
};

private _stuckSince = _extra getOrDefault ["stuckSince", -1];
if (_stuckSince < 0) exitWith {
    _extra set ["stuckSince", CBA_missionTime];
};
if (CBA_missionTime - _stuckSince < 20) exitWith {};
if ((call FUNC(getHumanPlayersServer)) findIf { _x distance _vehicle < 200 } != -1) exitWith {};

private _road = [getPosATL _vehicle, 150] call BIS_fnc_nearestRoad;
if (isNull _road) exitWith {};
_vehicle setPosATL ((getPosATL _road) vectorAdd [0, 0, 0.3]);
_vehicle setVectorUp surfaceNormal getPosATL _road;
_extra set ["stuckSince", -1];
