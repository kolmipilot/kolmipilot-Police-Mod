#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates and applies dispatch incident requests on the server.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Requesting unit <OBJECT>
 * 2: Request type <STRING>
 * 3: Request data <ANY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_unit", objNull, [objNull]],
    ["_action", "", [""]],
    ["_data", createHashMap, [createHashMap, [] , ""]]
];
TRACE_3("Dispatch request received: owner=%1 unit=%2 action=%3",_senderOwner,_unit,_action);
private _sendResponse = {
    params ["_success", "_code"];
    [QGVAR(dispatchResponse), [_success, _code], _unit] call CBA_fnc_targetEvent;
};
if (!([_senderOwner, _unit] call EFUNC(common,isValidSender)) || {!alive _unit}) exitWith {
    TRACE_3("Dispatch request rejected by sender validation: sender=%1 unit=%2 action=%3",_senderOwner,_unit,_action);
};

private _isPolice = [_unit] call EFUNC(common,isPolice);
private _isEMS = [_unit] call EFUNC(common,isEMS);
private _isDispatcher = [_unit] call EFUNC(database,isDispatcher);
private _isZeusCreate = _action isEqualTo "createZeus" && {!isNull (getAssignedCuratorLogic _unit)};
TRACE_5("Dispatch request role check: unit=%1 police=%2 ems=%3 dispatcher=%4 zeus=%5",_unit,_isPolice,_isEMS,_isDispatcher,_isZeusCreate);
if (!_isPolice && {!_isEMS} && {!_isDispatcher} && {!_isZeusCreate}) exitWith {
    [false, "unauthorized"] call _sendResponse;
};
if (_isZeusCreate) then {_action = "create"};

if (_action isEqualTo "sync") exitWith {
    [_unit, _data isEqualTo "all"] call FUNC(syncDispatchServer);
    [true, "synced"] call _sendResponse;
};

private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
private _personsTable = ["persons"] call EFUNC(database,getTableServer);
if (isNil "_incidentsTable" || {isNil "_personsTable"}) exitWith {
    TRACE_1("Dispatch request rejected because database tables are unavailable; action=%1",_action);
    diag_log "[kolmip] Dispatch request rejected: required database tables are not initialized.";
    [false, "database_error"] call _sendResponse;
};

switch (_action) do {
    case "create": {
        ([_unit, _data, _isZeusCreate, _isPolice, _isDispatcher] call FUNC(createDispatchIncidentServer)) call _sendResponse;
    };

    case "assign": {
        ([_data, _isDispatcher] call FUNC(assignDispatchUnitsServer)) call _sendResponse;
    };

    case "requestEMS": {
        ([_unit, _data, _isPolice, _isDispatcher] call FUNC(requestDispatchEMSServer)) call _sendResponse;
    };

    case "joinEMS": {
        if (!_isEMS || {!(_data isEqualType "")}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        private _incident = ["incidents", _data] call EFUNC(database,getRecordServer);
        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        private _assignedEMSUnits = _incident getOrDefault ["assignedEMSUnits", []];
        if (
            count _incident == 0
            || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
            || {!(_incident getOrDefault ["emsRequested", false]) && {!(_personId in _assignedEMSUnits)}}
        ) exitWith {
            [false, "not_found"] call _sendResponse;
        };

        private _respondingEMSUnits = _incident getOrDefault ["respondingEMSUnits", []];
        _respondingEMSUnits pushBackUnique _personId;
        _incident set ["respondingEMSUnits", _respondingEMSUnits];
        _incident set ["emsStatus", "Responding"];
        if ((_incident getOrDefault ["status", ""]) isEqualTo "Open") then {
            _incident set ["status", "In Progress"];
        };
        private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
        if (_saveResult select 0) then {
            [_incident] call FUNC(updateDispatchIncidentServer);
            [QGVAR(dispatchStartTask), [_incident], _unit] call CBA_fnc_targetEvent;
            [true, "joined"] call _sendResponse;
        } else {
            [false, "save_failed"] call _sendResponse;
        };
    };

    case "join": {
        if (!_isPolice || {!(_data isEqualType "")}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        private _incidentId = _data;
        private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
        if (
            count _incident == 0
            || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
        ) exitWith {
            [false, "not_found"] call _sendResponse;
        };

        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        private _respondingUnits = _incident getOrDefault ["respondingUnits", []];
        if !([_unit, _incident] call FUNC(canViewIncident)) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };

        _respondingUnits pushBackUnique _personId;
        _incident set ["respondingUnits", _respondingUnits];
        if ((_incident getOrDefault ["status", ""]) isEqualTo "Open") then {
            _incident set ["status", "In Progress"];
        };
        private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
        if (_saveResult select 0) then {
            [_incident] call FUNC(updateDispatchIncidentServer);
            [QGVAR(dispatchStartTask), [_incident], _unit] call CBA_fnc_targetEvent;
            [true, "joined"] call _sendResponse;
        } else {
            [false, "save_failed"] call _sendResponse;
        };
    };

    case "completeEMS": {
        if (!_isEMS || {!(_data isEqualType "")}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        private _incident = ["incidents", _data] call EFUNC(database,getRecordServer);
        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        if (
            count _incident == 0
            || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
            || {!(_personId in (_incident getOrDefault ["respondingEMSUnits", []]))}
        ) exitWith {
            [false, "not_ems_responder"] call _sendResponse;
        };

        _incident set ["emsStatus", "Completed"];
        private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
        if (_saveResult select 0) then {
            [_incident] call FUNC(updateDispatchIncidentServer);
            {
                private _responder = [_x] call FUNC(getDispatchUnitServer);
                if (!isNull _responder && {[_responder] call EFUNC(common,isEMS)}) then {
                    [QGVAR(dispatchCompleteTask), [_incident getOrDefault ["id", ""]], _responder] call CBA_fnc_targetEvent;
                };
            } forEach (_incident getOrDefault ["respondingEMSUnits", []]);
            [true, "ems_completed"] call _sendResponse;
        } else {
            [false, "save_failed"] call _sendResponse;
        };
    };

    case "complete": {
        ([_unit, _data, _isPolice] call FUNC(completeDispatchIncidentServer)) call _sendResponse;
    };

    default {
        [false, "invalid"] call _sendResponse;
    };
};
