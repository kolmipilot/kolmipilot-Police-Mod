#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Creates or updates an explicitly registered vehicle with vehicle type support (civilian, police, EMS).
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Plate <STRING> (Default: "")
 * 2: Owner person ID or UID <STRING> (Default: "")
 * 3: Wanted <BOOL> (Default: false)
 * 4: Wanted reason <STRING> (Default: "")
 * 5: Notes <STRING> (Default: "")
 * 6: Vehicle service type ("civilian"|"police"|"ems" or 0|1|2) <STRING, NUMBER> (Default: "civilian")
 *
 * Return Value:
 * [Success, Vehicle ID] <ARRAY>
 *
 * Public: No
 */

params [
    ["_vehicle", objNull, [objNull]],
    ["_plate", "", [""]],
    ["_ownerIdentifier", "", [""]],
    ["_isWanted", false, [false]],
    ["_wantedReason", "", [""]],
    ["_notes", "", [""]],
    ["_vehicleType", "civilian", ["", 0]]
];
if (!isServer || {isNull _vehicle} || {_vehicle isKindOf "CAManBase"}) exitWith { [false, ""] };

private _typeStr = switch (_vehicleType) do {
    case 1;
    case "police": { "police" };
    case 2;
    case "ems": { "ems" };
    default { "civilian" };
};

if (isNil QGVAR(tables)) exitWith {
    private _pending = missionNamespace getVariable [QGVAR(pendingVehicleRegistrations), []];
    _pending pushBack [_vehicle, _plate, _ownerIdentifier, _isWanted, _wantedReason, _notes, _typeStr];
    missionNamespace setVariable [QGVAR(pendingVehicleRegistrations), _pending];
    [true, "PENDING"]
};
if (_plate isEqualTo "") then {
    _plate = getPlateNumber _vehicle;
};
private _vehicleId = _vehicle getVariable [QGVAR(vehicleId), ""];
private _record = createHashMapFromArray [
    ["vehicleId", _vehicleId],
    ["plate", _plate],
    ["ownerId", _ownerIdentifier],
    ["className", typeOf _vehicle],
    ["displayName", getText (configOf _vehicle >> "displayName")],
    ["vehicleType", _typeStr],
    ["isPolice", _typeStr isEqualTo "police"],
    ["isEMS", _typeStr isEqualTo "ems"],
    ["isWanted", _isWanted],
    ["wantedReason", _wantedReason],
    ["notes", _notes],
    ["netId", netId _vehicle]
];

private _result = [_record] call FUNC(saveVehicleRecordServer);
if (_result select 0) then {
    // The supplied object is available even when objectFromNetId cannot resolve it.
    private _saved = ["vehicles", _result select 1] call FUNC(getRecordServer);
    _vehicle setVariable [QGVAR(vehicleId), _result select 1, true];
    _vehicle setVariable [QGVAR(plate), _saved getOrDefault ["plate", toUpper _plate], true];
    _vehicle setVariable [QGVAR(isWanted), _isWanted, true];
    [QGVAR(recordChanged), ["vehicles", _result select 1, "save"]] call CBA_fnc_globalEvent;
};
_result
