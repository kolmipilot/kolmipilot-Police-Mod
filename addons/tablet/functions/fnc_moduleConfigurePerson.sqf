#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies the selected danger level and status to synchronized persons, then registers associated vehicles.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized objects <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_logic", "_units", "_activated"];
if (!_activated || {!isServer} || {isNull _logic}) exitWith {};

private _status = _logic getVariable ["Status", 0];
private _dangerLevel = _logic getVariable ["DangerLevel", -1];
private _wantedReason = _logic getVariable ["WantedReason", ""];
private _registerVehicle = _logic getVariable ["RegisterVehicle", true];
private _isDispatcher = _logic getVariable ["IsDispatcher", false];
private _isEMS = _logic getVariable ["IsEMS", false];

private _persons = _units select { !isNull _x && {_x isKindOf "CAManBase"} };
private _vehicles = _units select { !isNull _x && {_x isKindOf "AllVehicles"} && {!(_x isKindOf "CAManBase")} };

{
    [_x, _dangerLevel] call EFUNC(database,setConfiguredPersonDanger);
} forEach _persons;

if (_status in [1, 2, 3, 4]) then {
    {
        if !([_x, _status, _wantedReason] call EFUNC(database,registerConfiguredPerson)) then {
            diag_log format ["[kolmip] Person configuration failed for %1 (side %2).", name _x, side _x];
        };
    } forEach _persons;
};

{
    _x setVariable [QEGVAR(database,personStatusValue), _status, true];
    [_x, _isDispatcher] call EFUNC(database,setConfiguredDispatcher);
    [_x, _isEMS || {_status == 4}] call EFUNC(database,setConfiguredEMS);
} forEach _persons;

if !(_status in [1, 2, 3, 4]) exitWith {};

private _firstPersonId = if (_persons isNotEqualTo []) then {
    (_persons select 0) getVariable [QEGVAR(database,personId), ""]
} else {
    ""
};

private _roleType = switch (_status) do {
    case 1: { "innocent" };
    case 2: { "wanted" };
    case 3: { "police" };
    case 4: { "ems" };
    default { "civilian" };
};

private _isWanted = _status == 2;
    private _notes = switch (_status) do {
        case 3: { "Police Service Vehicle" };
        case 4: { "EMS Emergency Vehicle" };
        default { "" };
    };

if (_vehicles isNotEqualTo []) then {
        [{
        params ["_vehicles", "_firstPersonId", "_isWanted", "_wantedReason", "_notes", "_roleType"];
        {
            if (!isNull _x) then {
                private _existingPlate = _x getVariable [QEGVAR(database,plate), ""];
                [_x, _existingPlate, _firstPersonId, _isWanted, _wantedReason, _notes, _roleType] call EFUNC(database,registerVehicleServer);
            };
        } forEach _vehicles;
        }, [_vehicles, _firstPersonId, _isWanted, _wantedReason, _notes, _roleType]] call CBA_fnc_execNextFrame;
} else {
    if (_registerVehicle && {_status in [1, 2, 3, 4]}) then {
        [{
            params ["_persons", "_roleType"];
            {
                if (!isNull _x) then {
                    [_x, _roleType] call EFUNC(database,registerAssignedRoleVehicle);
                };
            } forEach _persons;
        }, [_persons, _roleType]] call CBA_fnc_execNextFrame;
    };
};
