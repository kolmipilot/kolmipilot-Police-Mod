#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Marks a mission as finished and starts the cleanup countdown.
 *
 * Arguments:
 * 0: Mission ID <STRING>
 * 1: Result: "resolved" or "expired" <STRING>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Public: No
 */

params [["_missionId", "", [""]], ["_result", "resolved", [""]]];
private _mission = GVAR(activeMissions) getOrDefault [_missionId, createHashMap];
if ((_mission getOrDefault ["state", ""]) isNotEqualTo "active") exitWith { false };

_mission set ["state", _result];
_mission set ["completedAt", CBA_missionTime];

// Incidents that no officer joined are closed automatically. Responding officers close their own.
private _incidentId = _mission get "incidentId";
if (_incidentId isNotEqualTo "") then {
    private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
    if ((_incident getOrDefault ["status", ""]) isEqualTo "Open") then {
        [_incidentId, LSTRING(Incident_AutoClosed)] call EFUNC(tablet,closeIncidentServer);
    };
};
[QGVAR(missionResolved), [_missionId, _mission]] call CBA_fnc_localEvent;
true
