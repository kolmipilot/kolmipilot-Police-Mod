#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Replaces one locally cached dispatch record with a server update.
 *
 * Arguments:
 * 0: Updated incident <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_incident", createHashMap, [createHashMap]]];
if (!hasInterface || {count _incident == 0}) exitWith {};

private _incidents = +(missionNamespace getVariable [QGVAR(dispatchIncidents), []]);
private _incidentId = _incident getOrDefault ["id", ""];
private _index = _incidents findIf {(_x getOrDefault ["id", ""]) isEqualTo _incidentId};
TRACE_2("Received dispatch incident update: id=%1 index=%2",_incidentId,_index);
if (_index < 0) then {
    _incidents pushBack _incident;
} else {
    _incidents set [_index, _incident];
};
[_incidents, missionNamespace getVariable [QGVAR(dispatchRoster), []]] call FUNC(receiveDispatchSync);
