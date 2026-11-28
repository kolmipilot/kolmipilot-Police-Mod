#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers any vehicle assigned to or synchronized with a unit as a role vehicle (police, EMS, civilian).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Role type ("police"|"ems"|"civilian") <STRING> (Default: "police")
 *
 * Return Value:
 * Registered vehicle object or objNull <OBJECT>
 *
 * Example:
 * [player, "police"] call kolmip_database_fnc_registerAssignedRoleVehicle;
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_roleType", "police", ["civilian"]]
];

if (!isServer || {isNull _unit}) exitWith { objNull };

private _vehicle = objNull;
if (vehicle _unit isNotEqualTo _unit && {vehicle _unit isKindOf "AllVehicles"} && {!(vehicle _unit isKindOf "CAManBase")}) then {
    _vehicle = vehicle _unit;
};
if (isNull _vehicle && {!isNull (assignedVehicle _unit)}) then {
    _vehicle = assignedVehicle _unit;
};
if (isNull _vehicle) then {
    {
        if (!isNull _x && {_x isKindOf "AllVehicles"} && {!(_x isKindOf "CAManBase")}) exitWith {
            _vehicle = _x;
        };
    } forEach (synchronizedObjects _unit);
};

if (isNull _vehicle) exitWith { objNull };

private _personId = _unit getVariable [QGVAR(personId), ""];
private _notes = switch (_roleType) do {
    case "police": { "Assigned Police Patrol Vehicle" };
    case "ems": { "Assigned EMS Emergency Vehicle" };
    default { "Registered Vehicle" };
};

[{
    params ["_vehicle", "_personId", "_notes", "_roleType"];
    if (!isNull _vehicle) then {
        private _existingPlate = _vehicle getVariable [QGVAR(plate), ""];
        [_vehicle, _existingPlate, _personId, false, "", _notes, _roleType] call FUNC(registerVehicleServer);
    };
}, [_vehicle, _personId, _notes, _roleType]] call CBA_fnc_execNextFrame;


_vehicle
