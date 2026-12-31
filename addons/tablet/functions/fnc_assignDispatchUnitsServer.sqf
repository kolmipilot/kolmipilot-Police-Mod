#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Assigns units to a dispatch incident.
 *
 * Arguments:
 * 0: Incident ID and person record IDs <ARRAY>
 * 1: Unit is a dispatcher <BOOL>
 *
 * Return Value:
 * Success and response code <ARRAY>
 *
 * Public: No
 */

params ["_data", "_isDispatcher"];
if (!_isDispatcher) exitWith {
    [false, "unauthorized"]
};
if (!(_data isEqualType []) || {count _data < 2}) exitWith {
    [false, "invalid"]
};
if (
    !((_data select 0) isEqualType "")
    || {!((_data select 1) isEqualType [])}
    || {count (_data select 1) > 20}
) exitWith {
    [false, "invalid"]
};
_data params [
    ["_incidentId", "", [""]],
    ["_requestedAssignments", [], [[]]]
];
private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
if (count _incident == 0 || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}) exitWith {
    [false, "not_found"]
};

private _assignedUnits = _incident getOrDefault ["assignedUnits", []];
private _assignedEMSUnits = _incident getOrDefault ["assignedEMSUnits", []];
private _newAssignments = [];
private _validAssignments = true;
{
    private _assignedUnit = if (_x isEqualType "") then {[_x] call FUNC(getDispatchUnitServer)} else {objNull};
    if (isNull _assignedUnit) exitWith {
        _validAssignments = false;
    };
    private _assignedRecord = ["persons", _x] call EFUNC(database,getRecordServer);
    private _targetAssignments = [_assignedUnits, _assignedEMSUnits] select (_assignedRecord getOrDefault ["isEMS", false]);
    if !(_x in _targetAssignments) then {
        _targetAssignments pushBackUnique _x;
        _newAssignments pushBackUnique _x;
    };
} forEach _requestedAssignments;
if (!_validAssignments) exitWith {
    diag_log format ["[kolmip] Assignment rejected for dispatch incident %1.", _incidentId];
    [false, "invalid_assignment"]
};

_incident set ["assignedUnits", _assignedUnits];
_incident set ["assignedEMSUnits", _assignedEMSUnits];
if (_assignedEMSUnits isNotEqualTo []) then {
    _incident set ["emsRequested", true];
    if ((_incident getOrDefault ["emsStatus", "Not Requested"]) isEqualTo "Not Requested") then {
        _incident set ["emsStatus", "Requested"];
    };
};
private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
if (_saveResult select 0) then {
    [_incident] call FUNC(updateDispatchIncidentServer);
    [_newAssignments, _incident] call FUNC(notifyAssignedUnitsServer);
    [true, "assigned"]
} else {
    [false, "save_failed"]
};
