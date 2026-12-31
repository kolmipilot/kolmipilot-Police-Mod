#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Makes a group move through positions in an endless loop.
 *
 * Arguments:
 * 0: Group <GROUP>
 * 1: Positions <ARRAY>
 * 2: Speed mode <STRING>
 * 3: Behaviour <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_group", "_positions", "_speed", "_behaviour"];
_group setBehaviour _behaviour;
_group setSpeedMode _speed;
{
    private _waypoint = _group addWaypoint [_x, 0];
    _waypoint setWaypointType "MOVE";
    _waypoint setWaypointSpeed _speed;
    _waypoint setWaypointBehaviour _behaviour;
    _waypoint setWaypointCompletionRadius 20;
} forEach _positions;
private _cycle = _group addWaypoint [_positions select 0, 0];
_cycle setWaypointType "CYCLE";
