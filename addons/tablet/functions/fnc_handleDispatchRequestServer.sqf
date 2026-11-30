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
private _isLocalServerRequest = isServer && {remoteExecutedOwner == 0} && {!isNull _unit} && {local _unit};
TRACE_1("Dispatch request is local server request: %1",_isLocalServerRequest);
if (
    !isServer
    || {isNull _unit}
    || {!isPlayer _unit}
    || {!alive _unit}
    || {!_isLocalServerRequest && {_senderOwner <= 0}}
    || {!_isLocalServerRequest && {owner _unit != _senderOwner}}
    || {remoteExecutedOwner > 0 && {remoteExecutedOwner != _senderOwner}}
) exitWith {
    TRACE_4("Dispatch request rejected by sender validation: sender=%1 unit=%2 action=%3 remoteOwner=%4",_senderOwner,_unit,_action,remoteExecutedOwner);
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
    [_unit] call FUNC(syncDispatchServer);
    [true, "synced"] call _sendResponse;
};

private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
private _personsTable = ["persons"] call EFUNC(database,getTableServer);
if (isNil "_incidentsTable" || {isNil "_personsTable"}) exitWith {
    TRACE_1("Dispatch request rejected because database tables are unavailable; action=%1",_action);
    diag_log "[kolmip] Dispatch request rejected: required database tables are not initialized.";
    [false, "database_error"] call _sendResponse;
};

private _requestUnitById = {
    params [["_personId", "", [""]]];
    private _personRecord = (_personsTable get "records") getOrDefault [_personId, createHashMap];
    private _recordIsPolice = _personRecord getOrDefault ["isPolice", false];
    private _recordIsEMS = _personRecord getOrDefault ["isEMS", false];
    if (count _personRecord == 0 || {!_recordIsPolice && {!_recordIsEMS}}) exitWith { objNull };
    private _candidate = objectFromNetId (_personRecord getOrDefault ["netId", ""]);
    if (
        isNull _candidate
        || {!isPlayer _candidate}
        || {!alive _candidate}
        || {!((_recordIsPolice && {[_candidate] call EFUNC(common,isPolice)}) || {_recordIsEMS && {[_candidate] call EFUNC(common,isEMS)}})}
        || {_candidate getVariable [QEGVAR(database,personId), ""] != _personId}
    ) exitWith { objNull };
    _candidate
};

private _sendToAssignedUnits = {
    params ["_personIds", "_incident"];
    {
        private _assignedUnit = [_x] call _requestUnitById;
        if (!isNull _assignedUnit) then {
            [
                QGVAR(dispatchNotification),
                [_incident getOrDefault ["id", ""], _incident getOrDefault ["title", ""], _incident getOrDefault ["description", ""], "assigned"],
                _assignedUnit
            ] call CBA_fnc_targetEvent;
        };
    } forEach _personIds;
};

switch (_action) do {
    case "create": {
        if (!_isZeusCreate && {!_isPolice} && {!_isDispatcher}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        if !(_data isEqualType createHashMap) exitWith {
            [false, "invalid"] call _sendResponse;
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
            [false, "invalid"] call _sendResponse;
        };

        private _createdBy = if (_isZeusCreate) then {""} else {_unit getVariable [QEGVAR(database,personId), ""]};
        if (!_isZeusCreate && {_createdBy isEqualTo ""}) exitWith {
            diag_log format ["[kolmip] Dispatch incident creation rejected for %1: no registered person ID.", name _unit];
            [false, "registration_error"] call _sendResponse;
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
                    if (!(_x isEqualType "") || {isNull ([_x] call _requestUnitById)}) exitWith {
                        _validAssignments = false;
                    };
                    _assignedUnits pushBackUnique _x;
                } forEach _requestedAssignments;
            };
        };
        if (!_validAssignments) exitWith {
            [false, "invalid_assignment"] call _sendResponse;
        };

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
            [false, "save_failed"] call _sendResponse;
        };

        TRACE_1("Dispatch incident saved; sending update: %1",_incidentId);
        [_incident] call FUNC(updateDispatchIncidentServer);
        [_assignedUnits, _incident] call _sendToAssignedUnits;
        [true, "created"] call _sendResponse;
    };

    case "assign": {
        if (!_isDispatcher) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        if (!(_data isEqualType []) || {count _data < 2}) exitWith {
            [false, "invalid"] call _sendResponse;
        };
        if (
            !((_data select 0) isEqualType "")
            || {!((_data select 1) isEqualType [])}
            || {count (_data select 1) > 20}
        ) exitWith {
            [false, "invalid"] call _sendResponse;
        };
        _data params [
            ["_incidentId", "", [""]],
            ["_requestedAssignments", [], [[]]]
        ];
        private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
        if (count _incident == 0 || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}) exitWith {
            [false, "not_found"] call _sendResponse;
        };

        private _assignedUnits = _incident getOrDefault ["assignedUnits", []];
        private _assignedEMSUnits = _incident getOrDefault ["assignedEMSUnits", []];
        private _newAssignments = [];
        private _validAssignments = true;
        {
            private _assignedUnit = if (_x isEqualType "") then {[_x] call _requestUnitById} else {objNull};
            if (isNull _assignedUnit) exitWith {
                _validAssignments = false;
            };
            private _assignedRecord = (_personsTable get "records") getOrDefault [_x, createHashMap];
            private _targetAssignments = [_assignedUnits, _assignedEMSUnits] select (_assignedRecord getOrDefault ["isEMS", false]);
            if !(_x in _targetAssignments) then {
                _targetAssignments pushBackUnique _x;
                _newAssignments pushBackUnique _x;
            };
        } forEach _requestedAssignments;
        if (!_validAssignments) exitWith {
            diag_log format ["[kolmip] Assignment rejected for dispatch incident %1.", _incidentId];
            [false, "invalid_assignment"] call _sendResponse;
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
            [_newAssignments, _incident] call _sendToAssignedUnits;
            [true, "assigned"] call _sendResponse;
        } else {
            [false, "save_failed"] call _sendResponse;
        };
    };

    case "requestEMS": {
        if (!(_isDispatcher || {_isPolice}) || {!(_data isEqualType "")}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        private _incident = ["incidents", _data] call EFUNC(database,getRecordServer);
        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        private _respondingUnits = _incident getOrDefault ["respondingUnits", []];
        if (
            count _incident == 0
            || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
            || {!_isDispatcher && {!(_personId in _respondingUnits)}}
        ) exitWith {
            [false, "not_responder"] call _sendResponse;
        };
        if (_incident getOrDefault ["emsRequested", false]) exitWith {
            [false, "ems_already_requested"] call _sendResponse;
        };

        _incident set ["emsRequested", true];
        _incident set ["emsStatus", "Requested"];
        private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
        if !(_saveResult select 0) exitWith {
            [false, "save_failed"] call _sendResponse;
        };
        [_incident] call FUNC(updateDispatchIncidentServer);
        {
            if (alive _x && {[_x] call EFUNC(common,isEMS)}) then {
                [
                    QGVAR(dispatchNotification),
                    [_incident getOrDefault ["id", ""], _incident getOrDefault ["title", ""], _incident getOrDefault ["description", ""], "ems_requested"],
                    _x
                ] call CBA_fnc_targetEvent;
            };
        } forEach allPlayers;
        [true, "ems_requested"] call _sendResponse;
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
        private _source = _incident getOrDefault ["source", ""];
        private _assignedUnits = _incident getOrDefault ["assignedUnits", []];
        private _respondingUnits = _incident getOrDefault ["respondingUnits", []];
        private _canView = _source in ["dispatcher", "zeus"]
            || {GVAR(sharePoliceIncidents)}
            || {_personId in _assignedUnits}
            || {_personId in _respondingUnits}
            || {(_incident getOrDefault ["createdBy", ""]) isEqualTo _personId};
        if (!_canView) exitWith {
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
                private _responder = [_x] call _requestUnitById;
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
        if (!_isPolice || {!(_data isEqualType [])} || {count _data < 3}) exitWith {
            [false, "unauthorized"] call _sendResponse;
        };
        if (
            !((_data select 0) isEqualType "")
            || {!((_data select 1) isEqualType "")}
            || {!((_data select 2) isEqualType "")}
            || {count _data > 3 && {!((_data select 3) isEqualType "")}}
            || {count _data > 4 && {!((_data select 4) isEqualType "")}}
        ) exitWith {
            [false, "invalid"] call _sendResponse;
        };
        _data params [
            ["_incidentId", "", [""]],
            ["_closingReason", "", [""]],
            ["_noteText", "", [""]],
            ["_linkType", "", [""]],
            ["_linkId", "", [""]]
        ];
        if (
            count _closingReason > 500
            || {count _noteText > 700}
            || {_closingReason isEqualTo "" && {_noteText isEqualTo ""}}
        ) exitWith {
            [false, "invalid_closing"] call _sendResponse;
        };
        private _linkedRecordName = "";
        private _linkValidationFailure = "";
        if (_linkType isNotEqualTo "" || {_linkId isNotEqualTo ""}) then {
            if !(_linkType in ["persons", "vehicles"]) then {
                _linkValidationFailure = "unsupported_type";
            };
            if (_linkValidationFailure isEqualTo "" && {_linkId isEqualTo ""}) then {
                _linkValidationFailure = "missing_record_id";
            };
            if (_linkValidationFailure isEqualTo "" && {count _linkId > 80}) then {
                _linkValidationFailure = "record_id_too_long";
            };
            if (_linkValidationFailure isEqualTo "" && {_noteText isEqualTo ""}) then {
                _linkValidationFailure = "note_required";
            };
            if (_linkValidationFailure isEqualTo "") then {
                private _linkedRecord = [_linkType, _linkId] call EFUNC(database,getRecordServer);
                if (count _linkedRecord == 0) then {
                    _linkValidationFailure = "record_not_found";
                } else {
                    _linkedRecordName = if (_linkType isEqualTo "persons") then {
                        _linkedRecord getOrDefault ["fullName", _linkId]
                    } else {
                        _linkedRecord getOrDefault ["plate", _linkedRecord getOrDefault ["vehicleId", _linkId]]
                    };
                };
            };
        };
        if (_linkValidationFailure isNotEqualTo "") exitWith {
            TRACE_2("Dispatch completion rejected linked record: type=%1 reason=%2",_linkType,_linkValidationFailure);
            [false, "invalid_link"] call _sendResponse;
        };

        private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        if (
            count _incident == 0
            || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
            || {!(_personId in (_incident getOrDefault ["respondingUnits", []]))}
        ) exitWith {
            [false, "not_responder"] call _sendResponse;
        };

        if (_closingReason isNotEqualTo "") then {
            _incident set ["closingReason", _closingReason];
        };
        if (_noteText isNotEqualTo "") then {
            private _notes = _incident getOrDefault ["notes", []];
            _notes pushBack createHashMapFromArray [
                ["author", name _unit],
                ["date", str (systemTime)],
                ["text", _noteText],
                ["linkedRecordType", _linkType],
                ["linkedRecordId", _linkId],
                ["linkedRecordName", _linkedRecordName]
            ];
            _incident set ["notes", _notes];
        };
        _incident set ["status", "Completed"];
        private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
        if (_saveResult select 0) then {
            [_incident] call FUNC(updateDispatchIncidentServer);
            {
                private _responder = [_x] call _requestUnitById;
                if (!isNull _responder) then {
                    [QGVAR(dispatchCompleteTask), [_incident getOrDefault ["id", ""]], _responder] call CBA_fnc_targetEvent;
                };
            } forEach ((_incident getOrDefault ["respondingUnits", []]) + (_incident getOrDefault ["respondingEMSUnits", []]));
            [true, "completed"] call _sendResponse;
        } else {
            [false, "save_failed"] call _sendResponse;
        };
    };
    default {
        [false, "invalid"] call _sendResponse;
    };
};
