#include "..\script_component.hpp"
/*
 * Description: Looks up a vehicle by its registered ID or visible plate.
 * Arguments: 0: Officer <OBJECT>, 1: Vehicle <OBJECT>
 * Return Value: None
 */

params [
    ["_officer", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]]
];
if !([_officer, _vehicle] call FUNC(canRadioCheckVehicle)) exitWith {};

private _plate = [_vehicle] call FUNC(getVehiclePlate);
if (_plate isEqualTo "") then {
    _plate = getPlateNumber _vehicle;
};
private _vehicleId = _vehicle getVariable [QEGVAR(database,vehicleId), ""];
if (_plate isEqualTo "" && _vehicleId isEqualTo "") exitWith {
    [_officer, "", createHashMap] call FUNC(showRadioVehicle);
};

// An exact plate lookup returns one full record instead of a page of search results.
([[toUpper _plate, "plate"], [_vehicleId, ""]] select (_vehicleId isNotEqualTo "")) params ["_lookupValue", "_lookupField"];
[
    "vehicles",
    _lookupValue,
    {
        params ["_record", "_args", "_found"];
        _args params ["_officer", "_plate"];
        [_officer, _plate, [createHashMap, _record] select _found] call FUNC(showRadioVehicle);
    },
    [_officer, _plate],
    _lookupField
] call EFUNC(database,getRecord);
