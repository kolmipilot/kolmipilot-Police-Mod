#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Assigns a new slow-speed waypoint route to a civilian group and loops via waypoint completion statement.
 *
 * Arguments:
 * 0: Civilian group <GROUP>
 * 1: Spawner ID <STRING> (optional; defaults to group variable)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_group", grpNull, [grpNull]],
    ["_spawnerId", "", [""]]
];
if (!isServer || {isNull _group} || {!local _group}) exitWith {};
if (side _group isNotEqualTo civilian) exitWith {};

private _leader = leader _group;
if (isNull _leader || {!alive _leader}) exitWith {};

if (
    _leader getVariable [QEGVAR(interactions,escapeActive), false]
    || {_leader getVariable [QEGVAR(interactions,stoppedForPolice), false]}
    || {_leader getVariable [QEGVAR(interactions,surrenderedForPolice), false]}
    || {_leader getVariable ["ace_captives_isHandcuffed", false]}
    || {_leader getVariable ["ace_captives_isSurrendering", false]}
) exitWith {};

if (_spawnerId isEqualTo "") then {
    _spawnerId = _group getVariable [QGVAR(spawnerId), ""];
};
if (_spawnerId isEqualTo "" || {isNil QGVAR(spawners)}) exitWith {};

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0) exitWith {};

private _isVehicle = !isNull objectParent _leader;
private _route = [_spawner, getPosATL _leader, _isVehicle] call FUNC(generateRoutePositionsServer);
if (_route isEqualTo []) exitWith {};

for "_i" from (count waypoints _group - 1) to 0 step -1 do {
    deleteWaypoint [_group, _i];
};

_group setSpeedMode "LIMITED";

private _completionRadius = [5, 12] select _isVehicle;
private _lastIndex = (count _route) - 1;
private _firstWaypoint = [];

{
    private _wp = _group addWaypoint [_x, 0];
    _wp setWaypointType "MOVE";
    _wp setWaypointSpeed "LIMITED";
    _wp setWaypointCompletionRadius _completionRadius;

    if (_forEachIndex == 0) then {
        _firstWaypoint = _wp;
    };

    if (_forEachIndex == _lastIndex) then {
        _wp setWaypointStatements [
            "true",
            format [
                "if (isServer && {!isNil 'this'} && {alive this}) then { [group this] call %1; };",
                QFUNC(onRouteFinishedServer)
            ]
        ];
    };
} forEach _route;

if (_firstWaypoint isNotEqualTo []) then {
    _group setCurrentWaypoint _firstWaypoint;
};
