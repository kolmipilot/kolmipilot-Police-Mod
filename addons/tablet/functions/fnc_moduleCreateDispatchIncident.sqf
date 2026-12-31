#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Opens the Zeus incident form or creates an Eden module incident.
 *
 * Public: No
 */

params [
    ["_mode", "", [""]],
    ["_input", [], [[]]]
];
if (_mode isNotEqualTo "init") exitWith {};

_input params [
    ["_logic", objNull, [objNull]],
    ["_activated", true, [true]],
    ["_isCuratorPlaced", false, [true]]
];
if (isNull _logic) exitWith {};

if (_isCuratorPlaced) exitWith {
    if (_activated && {hasInterface} && {local _logic}) then {
        uiNamespace setVariable [QGVAR(zeusIncidentPosition), getPosATL _logic];
        createDialog QGVAR(zeusIncidentDialog);
    };
};
if (!isServer) exitWith {};

// Defer the mission-start module until Eden has finished its first initialization frame.
sleep 0.1;
if (isNull _logic) exitWith {};

private _triggers = synchronizedObjects _logic select {_x isKindOf "EmptyDetector"};
if (_triggers isNotEqualTo []) then {
    waitUntil {
        sleep 0.5;
        isNull _logic
        || {_triggers findIf {isNull _x || {!triggerActivated _x}} == -1}
    };
};
if (isNull _logic) exitWith {};

// The module can initialize before the database addon's postInit has created its tables.
private _databaseDeadline = diag_tickTime + 15;
waitUntil {
    sleep 0.1;
    isNull _logic
    || {!isNil { ["incidents"] call EFUNC(database,getTableServer) }}
    || {diag_tickTime > _databaseDeadline}
};
if (isNull _logic) exitWith {};

private _title = _logic getVariable ["Title", ""];
private _description = _logic getVariable ["Description", ""];
private _position = getPosATL _logic;
if (
    !(_title isEqualType "")
    || {!(_description isEqualType "")}
    || {count _title < 3}
    || {count _title > 80}
    || {count _description < 3}
    || {count _description > 700}
) exitWith {
    diag_log "[kolmip] Eden incident module requires a title (3-80 characters) and description (3-700 characters).";
};

private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
if (isNil "_incidentsTable") exitWith {
    diag_log "[kolmip] Eden incident module could not create an incident: the incidents table did not become available within 15 seconds.";
};
private _nextId = _incidentsTable getOrDefault ["nextId", 1000];
_incidentsTable set ["nextId", _nextId + 1];
private _incident = createHashMapFromArray [
    ["id", format ["INC_%1", _nextId]],
    ["title", _title],
    ["description", _description],
    ["position", [_position select 0, _position select 1, 0]],
    ["status", "Open"],
    ["source", "zeus"],
    ["createdBy", ""],
    ["createdByName", "Eden"],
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
private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
if !(_saveResult select 0) exitWith {
    diag_log format ["[kolmip] Failed to save Eden incident %1.", _incident get "id"];
};
[_incident] call FUNC(updateDispatchIncidentServer);
