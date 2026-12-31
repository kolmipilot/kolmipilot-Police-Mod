#include "..\script_component.hpp"
/*
 * Description: Publishes a dynamic mission as a tablet dispatch incident.
 * Arguments: 0: Mission ID <STRING>, 1: Active mission <HASHMAP>
 * Return Value: Incident ID or "" on failure <STRING>
 */
if (!isServer) exitWith { "" };
params ["_missionId", "_mission"];
private _table = ["incidents"] call EFUNC(database,getTableServer);
if (isNil "_table") exitWith {
    diag_log format ["[kolmip] Cannot publish mission %1: incidents table unavailable.", _missionId];
    ""
};
private _data = _mission getOrDefault ["data", createHashMap];
private _title = _data getOrDefault ["title", ""];
private _description = _data getOrDefault ["description", ""];
if (toUpper (_title select [0, 4]) isEqualTo "STR_") then { _title = localize _title; };
if (toUpper (_description select [0, 4]) isEqualTo "STR_") then { _description = localize _description; };
private _position = _data getOrDefault ["pos", [0, 0, 0]];
private _nextId = _table getOrDefault ["nextId", 1000];
_table set ["nextId", _nextId + 1];
private _incidentId = format ["INC_%1", _nextId];
private _incident = createHashMapFromArray [
    ["id", _incidentId],
    ["title", _title],
    ["description", _description],
    ["position", [_position select 0, _position select 1, 0]],
    ["status", "Open"],
    ["source", "system"],
    ["missionId", _missionId],
    ["missionType", _mission getOrDefault ["type", ""]],
    ["createdBy", ""],
    ["createdByName", "Dispatch"],
    ["createdAt", str (systemTime)],
    ["assignedUnits", []],
    ["respondingUnits", []],
    ["emsRequested", false],
    ["emsStatus", "Not Requested"],
    ["assignedEMSUnits", []],
    ["respondingEMSUnits", []],
    ["closingReason", ""],
    ["notes", []]
];
private _result = ["incidents", _incident] call EFUNC(database,setRecordServer);
if !(_result select 0) exitWith {
    diag_log format ["[kolmip] Failed to save incident for mission %1.", _missionId];
    ""
};
[_incident] call FUNC(updateDispatchIncidentServer);
_incidentId
