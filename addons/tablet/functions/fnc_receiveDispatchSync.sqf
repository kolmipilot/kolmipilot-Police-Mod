#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Applies a server dispatch snapshot to the local UI and map.
 *
 * Arguments:
 * 0: Incident records <ARRAY>
 * 1: Dispatcher roster <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_incidents", [], [[]]],
    ["_roster", [], [[]]],
    ["_hasOlder", false, [false]]
];
if (!hasInterface) exitWith {};
TRACE_2("Received dispatch snapshot: incidents=%1 roster=%2",count _incidents,count _roster);

{ [_x] call FUNC(localizeIncident) } forEach _incidents;
GVAR(dispatchIncidents) = _incidents;
GVAR(dispatchRoster) = _roster;
GVAR(dispatchHasOlder) = _hasOlder;

call FUNC(updateDispatchMarkers);
call FUNC(refreshDispatchView);

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (
    !isNull _display
    && {!([player] call EFUNC(common,isPolice))}
    && {!([player] call EFUNC(common,isEMS))}
    && {!([player] call EFUNC(database,isDispatcher))}
) then {
    closeDialog 0;
};
