#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Rebuilds the local map markers from the authorized incident snapshot.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!hasInterface) exitWith {};

private _incidentIds = GVAR(dispatchIncidents) apply { _x getOrDefault ["id", ""] };
{
    if !(_x in _incidentIds) then {
        deleteMarkerLocal _y;
        GVAR(dispatchMarkers) deleteAt _x;
    };
} forEach +GVAR(dispatchMarkers);

{
    [_x] call FUNC(updateDispatchMarker);
} forEach GVAR(dispatchIncidents);
