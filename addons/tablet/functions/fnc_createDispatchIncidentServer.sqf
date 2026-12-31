#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates and saves a new dispatch incident.
 *
 * Arguments:
 * 0: Requesting unit <OBJECT>
 * 1: Incident data <HASHMAP>
 * 2: Created by Zeus <BOOL>
 * 3: Unit is police <BOOL>
 * 4: Unit is a dispatcher <BOOL>
 *
 * Return Value:
 * Success and response code <ARRAY>
 *
 * Public: No
 */

params ["_unit", "_data", "_isZeusCreate", "_isPolice", "_isDispatcher"];
if (!_isZeusCreate && {!_isPolice} && {!_isDispatcher}) exitWith {
    [false, "unauthorized"]
};
if !(_data isEqualType createHashMap) exitWith {
    [false, "invalid"]
};
private _title = _data getOrDefault ["title", ""];
private _description = _data getOrDefault ["description", ""];
private _position = _data getOrDefault ["position", []];
TRACE_3("Validating dispatch incident request: title=%1 description=%2 position=%3",_title,_description,_position);
if (
    !(_title isEqualType "")
    || {!(_description isEqualType "")}
    || {!(_position isEqualType [])}
    || {count _title < 3}
    || {count _title > 80}
    || {count _description < 3}
    || {count _description > 700}
    || {count _position < 2}
    || {!((_position select 0) isEqualType 0)}
    || {!((_position select 1) isEqualType 0)}
    || {(_position select 0) < 0}
    || {(_position select 1) < 0}
    || {(_position select 0) > worldSize}
    || {(_position select 1) > worldSize}
) exitWith {
    [false, "invalid"]
};

private _createdBy = if (_isZeusCreate) then {""} else {_unit getVariable [QEGVAR(database,personId), ""]};
if (!_isZeusCreate && _createdBy isEqualTo "") exitWith {
    diag_log format ["[kolmip] Dispatch incident creation rejected for %1: no registered person ID.", name _unit];
    [false, "registration_error"]
};
private _source = if (_isZeusCreate) then {"zeus"} else {["police", "dispatcher"] select _isDispatcher};
private _assignedUnits = [];
private _validAssignments = true;
if (_source isEqualTo "dispatcher") then {
    private _requestedAssignments = _data getOrDefault ["assignedUnits", []];
    if (!(_requestedAssignments isEqualType []) || {count _requestedAssignments > 20}) then {
        _validAssignments = false;
    } else {
        {
            if (!(_x isEqualType "") || {isNull ([_x] call FUNC(getDispatchUnitServer))}) exitWith {
                _validAssignments = false;
            };
            _assignedUnits pushBackUnique _x;
        } forEach _requestedAssignments;
    };
};
if (!_validAssignments) exitWith {
    [false, "invalid_assignment"]
};

private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
private _nextId = _incidentsTable getOrDefault ["nextId", 1000];
_incidentsTable set ["nextId", _nextId + 1];
private _incidentId = format ["INC_%1", _nextId];
private _incident = createHashMapFromArray [
    ["id", _incidentId],
    ["title", _title],
    ["description", _description],
    ["position", [_position select 0, _position select 1, 0]],
    ["status", "Open"],
    ["source", _source],
    ["createdBy", _createdBy],
    ["createdByName", if (_isZeusCreate) then {"Zeus"} else {name _unit}],
    ["createdAt", str (systemTime)],
    ["assignedUnits", _assignedUnits],
    ["respondingUnits", []],
    ["emsRequested", false],
    ["emsStatus", "Not Requested"],
    ["assignedEMSUnits", []],
    ["respondingEMSUnits", []],
    ["closingReason", ""],
    ["notes", []]
];
private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
TRACE_2("Dispatch incident persistence result: id=%1 result=%2",_incidentId,_saveResult);
if !(_saveResult select 0) exitWith {
    diag_log format ["[kolmip] Failed to save dispatch incident %1.", _incidentId];
    [false, "save_failed"]
};

TRACE_1("Dispatch incident saved; sending update: %1",_incidentId);
[_incident] call FUNC(updateDispatchIncidentServer);
[_assignedUnits, _incident] call FUNC(notifyAssignedUnitsServer);
[true, "created"]
