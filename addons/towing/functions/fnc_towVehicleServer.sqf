#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Writes the tow entry to the database and moves the vehicle to the police car park, or removes it when there is none.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Officer <OBJECT>
 * 2: Officer name <STRING>
 * 3: Reason text or stringtable key <STRING>
 *
 * Return Value:
 * Vehicle was parked <BOOL>
 *
 * Public: No
 */

params ["_vehicle", ["_officer", objNull], ["_officerName", ""], ["_reason", ""]];
if (!isServer || {isNull _vehicle}) exitWith { false };

private _vehicleId = _vehicle getVariable [QEGVAR(database,vehicleId), ""];
if (_vehicleId isEqualTo "" && EGVAR(database,enableEncounterRegistration)) then {
    _vehicleId = ([_vehicle] call EFUNC(database,registerVehicleServer)) param [1, ""];
};
private _record = ["vehicles", _vehicleId] call EFUNC(database,getRecordServer);
if (count _record > 0) then {
    ["vehicles", _vehicleId, createHashMapFromArray [
        ["isTowed", true],
        ["towReason", _reason],
        ["towedBy", _officerName],
        ["towedAt", call EFUNC(database,getDateText)]
    ], true] call EFUNC(database,patchRecordServer);
};

private _plate = _record getOrDefault ["plate", ""];
if (_plate isEqualTo "") then { _plate = getText (configOf _vehicle >> "displayName") };
private _slot = if (alive _vehicle) then { [_vehicle] call FUNC(findParkingSlotServer) } else { [] };
private _isParked = _slot isNotEqualTo [];
if (_isParked) then {
    _slot params ["_position", "_direction"];
    _vehicle setVariable [QGVAR(isTowed), true, true];
    _vehicle setVelocity [0, 0, 0];
    _vehicle setDir _direction;
    _vehicle setPosATL _position;
} else {
    deleteVehicle _vehicle;
};

if (!isNull _officer) then {
    [QGVAR(message), [[LSTRING(Msg_Removed), LSTRING(Msg_Parked)] select _isParked, [_plate]], _officer] call CBA_fnc_targetEvent;
};
// A player who owns the vehicle gets the reason.
private _ownerUid = (["persons", _record getOrDefault ["ownerId", ""]] call EFUNC(database,getRecordServer)) getOrDefault ["uid", ""];
if (_ownerUid isNotEqualTo "") then {
    private _index = allPlayers findIf { getPlayerUID _x isEqualTo _ownerUid };
    if (_index != -1) then {
        [QGVAR(message), [LSTRING(Msg_Owner), [_plate, _reason]], allPlayers select _index] call CBA_fnc_targetEvent;
    };
};
[QGVAR(vehicleTowed), [_vehicleId, _reason, _officer, _isParked]] call CBA_fnc_localEvent;
_isParked
