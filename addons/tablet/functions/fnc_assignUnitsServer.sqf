#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Assigns police officers to an incident on the server and notifies them.
 *
 * Arguments:
 * 0: Incident ID <STRING>
 * 1: Officers <ARRAY>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Public: No
 */

params [["_incidentId", "", [""]], ["_officers", [], [[]]]];
if (!isServer) exitWith { false };

private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
if ((_incident getOrDefault ["status", "Completed"]) isEqualTo "Completed") exitWith { false };

private _assignedUnits = _incident getOrDefault ["assignedUnits", []];
private _notify = [];
{
    private _personId = _x getVariable [QEGVAR(database,personId), ""];
    if (_personId isEqualTo "") then {
        [_x, 0] call EFUNC(database,registerConfiguredPerson);
        _personId = _x getVariable [QEGVAR(database,personId), ""];
    };
    if (_personId isNotEqualTo "" && {_assignedUnits pushBackUnique _personId != -1}) then {
        _notify pushBack _x;
    };
} forEach _officers;
if (_notify isEqualTo []) exitWith { false };

private _result = ["incidents", _incidentId, createHashMapFromArray [["assignedUnits", _assignedUnits]]] call EFUNC(database,patchRecordServer);
if !(_result select 0) exitWith { false };
[_result select 1] call FUNC(updateDispatchIncidentServer);
[
    QGVAR(dispatchNotification),
    [_incidentId, _incident getOrDefault ["title", ""], _incident getOrDefault ["description", ""], "assigned"],
    _notify
] call CBA_fnc_targetEvent;
true
