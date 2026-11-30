#include "..\script_component.hpp"

params [
    ["_senderOwner", -1, [0]],
    ["_requestingUnit", objNull, [objNull]],
    ["_action", "", [""]],
    ["_data", createHashMap, [createHashMap]]
];
TRACE_5("Zeus registration request received: sender=%1 owner=%2 unit=%3 action=%4 dataType=%5",_senderOwner,remoteExecutedOwner,_requestingUnit,_action,typeName _data);

private _respond = {
    params ["_success", "_code"];
    TRACE_3("Zeus registration response: unit=%1 success=%2 code=%3",_requestingUnit,_success,_code);
    if (!isNull _requestingUnit) then {
        [QGVAR(zeusRegistrationResponse), [_success, _code], _requestingUnit] call CBA_fnc_targetEvent;
    };
};
private _reject = {
    params ["_code"];
    TRACE_1("Zeus registration rejected: %1",_code);
    [false, _code] call _respond;
};

if (!isServer) exitWith {};
if (isNull _requestingUnit) exitWith { ["missing_unit"] call _reject; };
if !(_data isEqualType createHashMap) exitWith { ["invalid_data"] call _reject; };
if (!isPlayer _requestingUnit) exitWith { ["unit_not_player"] call _reject; };
if (!alive _requestingUnit) exitWith { ["unit_dead"] call _reject; };
private _isLocalServerRequest = remoteExecutedOwner == 0 && {local _requestingUnit};
TRACE_2("Zeus registration local server request: isLocal=%1 unitOwner=%2",_isLocalServerRequest,owner _requestingUnit);
if (!_isLocalServerRequest && {_senderOwner <= 0}) exitWith { ["missing_sender_owner"] call _reject; };
if (!_isLocalServerRequest && {owner _requestingUnit != _senderOwner}) exitWith { ["unit_owner_mismatch"] call _reject; };
if (remoteExecutedOwner > 0 && {remoteExecutedOwner != _senderOwner}) exitWith { ["remote_owner_mismatch"] call _reject; };

private _curatorLogic = getAssignedCuratorLogic _requestingUnit;
TRACE_2("Zeus registration curator check: unit=%1 logic=%2",_requestingUnit,_curatorLogic);
if (isNull _curatorLogic) exitWith { ["not_curator"] call _reject; };
if !(_action in ["person", "vehicle"]) exitWith { ["invalid_action"] call _reject; };

private _targetNetId = _data getOrDefault ["target", ""];
if !(_targetNetId isEqualType "") exitWith { ["invalid_target"] call _reject; };
private _target = objectFromNetId _targetNetId;
if (isNull _target) exitWith { ["target_not_found"] call _reject; };
TRACE_3("Zeus registration target resolved: action=%1 target=%2 netId=%3",_action,_target,_targetNetId);

switch (_action) do {
    case "person": {
        private _status = _data getOrDefault ["status", -1];
        private _danger = _data getOrDefault ["danger", -99];
        private _isDispatcher = _data getOrDefault ["isDispatcher", false];
        private _isEMS = _data getOrDefault ["isEMS", false];
        private _registerVehicle = _data getOrDefault ["registerVehicle", false];
        private _reason = _data getOrDefault ["wantedReason", ""];
        if (
            !(_target isKindOf "CAManBase")
            || {!(_status isEqualType 0)}
            || {!(_status in [0, 1, 2, 3, 4])}
            || {!(_danger isEqualType 0)}
            || {!(_danger in [-1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10])}
            || {!(_isDispatcher isEqualType false)}
            || {!(_isEMS isEqualType false)}
            || {!(_registerVehicle isEqualType false)}
            || {!(_reason isEqualType "")}
            || {count _reason > 500}
        ) exitWith { ["invalid_person_data"] call _reject; };

        TRACE_5("Applying Zeus person configuration: target=%1 status=%2 danger=%3 dispatcher=%4 ems=%5",_target,_status,_danger,_isDispatcher,_isEMS);
        private _personRegistered = [_target, _status, _reason] call EFUNC(database,registerConfiguredPerson);
        TRACE_2("Zeus person database registration: target=%1 result=%2",_target,_personRegistered);
        if (!_personRegistered) exitWith { ["person_save_failed"] call _reject; };

        private _dangerApplied = [_target, _danger] call EFUNC(database,setConfiguredPersonDanger);
        _target setVariable [QEGVAR(database,personStatusValue), _status, true];
        private _dispatcherApplied = [_target, _isDispatcher] call EFUNC(database,setConfiguredDispatcher);
        private _emsApplied = [_target, _isEMS || {_status == 4}] call EFUNC(database,setConfiguredEMS);
        private _personId = _target getVariable [QEGVAR(database,personId), ""];
        TRACE_4("Zeus person options applied: danger=%1 dispatcher=%2 ems=%3 personId=%4",_dangerApplied,_dispatcherApplied,_emsApplied,_personId);

        private _vehicleRegistered = true;
        if (_registerVehicle && {_status in [1, 2, 3, 4]}) then {
            private _roleType = ["civilian", "innocent", "wanted", "police", "ems"] select _status;
            _vehicleRegistered = [_target, _roleType] call EFUNC(database,registerAssignedRoleVehicle);
        };
        TRACE_2("Zeus person registration finished: target=%1 associatedVehicle=%2",_target,_vehicleRegistered);
        [true, "person_saved"] call _respond;
    };
    case "vehicle": {
        private _vehicleTypeIndex = _data getOrDefault ["type", -1];
        private _isWanted = _data getOrDefault ["isWanted", false];
        private _ownerNetId = _data getOrDefault ["owner", ""];
        private _plate = _data getOrDefault ["plate", ""];
        private _wantedReason = _data getOrDefault ["wantedReason", ""];
        private _notes = _data getOrDefault ["notes", ""];
        if (
            !(_target isKindOf "AllVehicles")
            || {_target isKindOf "CAManBase"}
            || {!(_vehicleTypeIndex isEqualType 0)}
            || {!(_vehicleTypeIndex in [0, 1, 2])}
            || {!(_isWanted isEqualType false)}
            || {!(_ownerNetId isEqualType "")}
            || {!(_plate isEqualType "")}
            || {count _plate > 10}
            || {!(_wantedReason isEqualType "")}
            || {!(_notes isEqualType "")}
        ) exitWith { ["invalid_vehicle_data"] call _reject; };
        if (_plate isEqualTo "") exitWith { ["native_plate_missing"] call _reject; };

        private _vehicleType = ["civilian", "police", "ems"] select _vehicleTypeIndex;
        private _owner = if (_ownerNetId isEqualTo "") then {objNull} else {objectFromNetId _ownerNetId};
        if (_ownerNetId isNotEqualTo "" && {isNull _owner}) exitWith { ["owner_not_found"] call _reject; };
        if (!isNull _owner && {!(_owner in crew _target)}) exitWith { ["owner_not_in_vehicle"] call _reject; };

        private _ownerId = "";
        if (!isNull _owner) then {
            private _ownerStatus = switch (_vehicleTypeIndex) do {
                case 1: {3};
                case 2: {4};
                default {0};
            };
            private _ownerRegistered = [_owner, _ownerStatus] call EFUNC(database,registerConfiguredPerson);
            _ownerId = _owner getVariable [QEGVAR(database,personId), ""];
            TRACE_3("Zeus vehicle owner registration: owner=%1 success=%2 personId=%3",_owner,_ownerRegistered,_ownerId);
            if (!_ownerRegistered) then {_ownerId = ""};
        };

        private _hasIvory = isClass (configFile >> "cfgPatches" >> "ivory_data");
        if (_hasIvory) then {[_target, _plate] call ivory_fnc_setLicense};
        private _saveResult = [_target, _plate, _ownerId, _isWanted, _wantedReason, _notes, _vehicleType] call EFUNC(database,registerVehicleServer);
        TRACE_3("Zeus vehicle save result: vehicle=%1 plate=%2 result=%3",_target,_plate,_saveResult);
        if !(_saveResult select 0) exitWith { ["vehicle_save_failed"] call _reject; };
        [true, "vehicle_saved"] call _respond;
    };
};
