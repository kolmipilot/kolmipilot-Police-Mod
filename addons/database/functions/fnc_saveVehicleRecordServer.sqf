#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates and stores a vehicle record and its person ownership link.
 *
 * Arguments:
 * 0: Vehicle record <HASHMAP>
 *
 * Return Value:
 * [Success, Vehicle ID] <ARRAY>
 *
 * Public: No
 */

params [["_recordData", createHashMap, [createHashMap]]];
if (!isServer || {count _recordData == 0}) exitWith { [false, ""] };

private _record = +_recordData;
private _plateInput = _record getOrDefault ["plate", ""];
if !(_plateInput isEqualType "") exitWith { [false, ""] };
private _plate = toUpper _plateInput;

private _table = ["vehicles"] call FUNC(getTableServer);
if (isNil "_table") exitWith { [false, ""] };
private _records = _table get "records";
private _vehicleId = _record getOrDefault ["vehicleId", ""];
private _netId = _record getOrDefault ["netId", ""];
if !(_vehicleId isEqualType "" && _netId isEqualType "") exitWith { [false, ""] };

if (_vehicleId isEqualTo "" && _netId isNotEqualTo "") then {
    _vehicleId = ["vehicles", "netId", _netId] call FUNC(findRecordIdServer);
};
if (_vehicleId isNotEqualTo "") then {
    private _existing = _records getOrDefault [_vehicleId, createHashMap];
    if (count _existing == 0 || {(_existing getOrDefault ["netId", ""]) isNotEqualTo _netId}) then {
        _vehicleId = "";
    };
};

if (_vehicleId isEqualTo "") then {
    private _nextId = _table getOrDefault ["nextId", 1000];
    _vehicleId = format ["VEH_%1", _nextId];
    _table set ["nextId", _nextId + 1];
};

if (_plate isEqualTo "") then {
    private _nextPlateId = _table getOrDefault ["nextPlateId", 1000];
    private _plateIndex = (_table get "indexes") get "plate";
    _plate = format ["KOL-%1", _nextPlateId];
    while {_plate in _plateIndex} do {
        _nextPlateId = _nextPlateId + 1;
        _plate = format ["KOL-%1", _nextPlateId];
    };
    _nextPlateId = _nextPlateId + 1;
    _table set ["nextPlateId", _nextPlateId];
};

private _plateChars = toArray _plate;
private _validPlate = count _plateChars >= 3 && {count _plateChars <= 10};
{
    if !(_x == 45 || {_x >= 48 && _x <= 57} || {_x >= 65 && _x <= 90}) exitWith {
        _validPlate = false;
    };
} forEach _plateChars;
if (!_validPlate) exitWith { [false, ""] };

private _ownerIdentifier = _record getOrDefault ["ownerId", ""];
if !(_ownerIdentifier isEqualType "") exitWith { [false, ""] };
private _ownerId = "";
private _ownerName = "";
private _ownerValid = true;
if (_ownerIdentifier isNotEqualTo "") then {
    private _owner = ["persons", _ownerIdentifier] call FUNC(getRecordServer);
    if (count _owner == 0) then {
        _owner = ["persons", ["persons", "uid", _ownerIdentifier] call FUNC(findRecordIdServer)] call FUNC(getRecordServer);
    };
    _ownerId = _owner getOrDefault ["id", ""];
    _ownerName = _owner getOrDefault ["fullName", ""];
    _ownerValid = _ownerId isNotEqualTo "";
};
if (!_ownerValid) exitWith { [false, ""] };

private _previousRecord = _records getOrDefault [_vehicleId, createHashMap];
if !((["vehicles", "plate", _plate] call FUNC(findRecordIdServer)) in ["", _vehicleId]) exitWith { [false, ""] };

_record set ["vehicleId", _vehicleId];
_record set ["plate", _plate];
_record set ["ownerId", _ownerId];
_record set ["ownerName", _ownerName];
private _className = _record getOrDefault ["className", ""];
private _displayName = _record getOrDefault ["displayName", ""];
private _isWanted = _record getOrDefault ["isWanted", false];
private _wantedReason = _record getOrDefault ["wantedReason", ""];
private _notes = _record getOrDefault ["notes", ""];
if !(_className isEqualType "" && _displayName isEqualType "" && _isWanted isEqualType false
    && _wantedReason isEqualType "" && _notes isEqualType "") exitWith { [false, ""] };
_record set ["className", _className];
_record set ["displayName", _displayName];
_record set ["isRegistered", true];
_record set ["isWanted", _isWanted];
_record set ["wantedReason", _wantedReason];
_record set ["notes", _notes];
_record set ["netId", _netId];

private _vehicleType = _record getOrDefault ["vehicleType", "civilian"];
private _isPolice = _record getOrDefault ["isPolice", _vehicleType isEqualTo "police"];
private _isEMS = _record getOrDefault ["isEMS", _vehicleType isEqualTo "ems"];
_record set ["vehicleType", _vehicleType];
_record set ["isPolice", _isPolice];
_record set ["isEMS", _isEMS];

private _oldOwnerId = _previousRecord getOrDefault ["ownerId", ""];
private _oldPlate = _previousRecord getOrDefault ["plate", ""];
if (_oldOwnerId isNotEqualTo "" && {_oldOwnerId isNotEqualTo _ownerId || _oldPlate isNotEqualTo _plate}) then {
    private _oldOwner = ["persons", _oldOwnerId] call FUNC(getRecordServer);
    if (count _oldOwner > 0) then {
        private _oldVehicles = _oldOwner getOrDefault ["vehicles", []];
        if (_oldVehicles isEqualType []) then {
            ["persons", _oldOwnerId, createHashMapFromArray [["vehicles", _oldVehicles - [_oldPlate]]]] call FUNC(patchRecordServer);
        };
    };
};

_record set ["revision", (_previousRecord getOrDefault ["revision", 0]) + 1];
_records set [_vehicleId, _record];
[_table, _vehicleId, _previousRecord, _record] call FUNC(updateIndexServer);
if (_ownerId isNotEqualTo "") then {
    private _owner = ["persons", _ownerId] call FUNC(getRecordServer);
    private _ownerVehicles = _owner getOrDefault ["vehicles", []];
    if !(_ownerVehicles isEqualType []) then {
        _ownerVehicles = [];
    };
    if (_ownerVehicles pushBackUnique _plate != -1) then {
        ["persons", _ownerId, createHashMapFromArray [["vehicles", _ownerVehicles]]] call FUNC(patchRecordServer);
    };
};

private _vehicle = objectFromNetId _netId;
if (!isNull _vehicle) then {
    _vehicle setVariable [QGVAR(vehicleId), _vehicleId, true];
    _vehicle setVariable [QGVAR(plate), _plate, true];
    _vehicle setVariable [QGVAR(isWanted), _record get "isWanted"];
    _vehicle setVariable [QGVAR(vehicleType), _vehicleType, true];
    _vehicle setVariable [QGVAR(isPolice), _isPolice, true];
    _vehicle setVariable [QGVAR(isEMS), _isEMS, true];
};

[true, _vehicleId]
