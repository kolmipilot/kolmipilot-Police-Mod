#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Handles completion of the final route waypoint and schedules a new looping route on the server.
 *
 * Arguments:
 * 0: Civilian group <GROUP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]]];
if (!isServer || {isNull _group} || {side _group isNotEqualTo civilian}) exitWith {};
if (_group getVariable [QGVAR(routePending), false]) exitWith {};

private _leader = leader _group;
if (isNull _leader || {!alive _leader}) exitWith {};

if (
    _leader getVariable [QEGVAR(interactions,escapeActive), false]
    || {_leader getVariable [QEGVAR(interactions,stoppedForPolice), false]}
    || {_leader getVariable [QEGVAR(interactions,surrenderedForPolice), false]}
    || {_leader getVariable ["ace_captives_isHandcuffed", false]}
    || {_leader getVariable ["ace_captives_isSurrendering", false]}
) exitWith {};

_group setVariable [QGVAR(routePending), true];
private _delay = if (!isNull objectParent _leader) then {
    0.5 + random 1
} else {
    1 + random 2
};

[
    {
        params ["_group"];
        if (isNull _group) exitWith {};
        _group setVariable [QGVAR(routePending), false];
        [_group] call FUNC(assignRouteServer);
    },
    [_group],
    _delay
] call CBA_fnc_waitAndExecute;
