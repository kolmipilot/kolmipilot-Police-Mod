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
if (_vehicleId isNotEqualTo "") exitWith {
    [
        "vehicles",
        _vehicleId,
        {
            params ["_record", "_args", "_found"];
            _args params ["_officer", "_plate"];
            [_officer, _plate, if (_found) then {_record} else {createHashMap}] call FUNC(showRadioVehicle);
        },
        [_officer, _plate]
    ] call EFUNC(database,getRecord);
};

if (_plate isEqualTo "") exitWith {
    [_officer, "", createHashMap] call FUNC(showRadioVehicle);
};
[
    createHashMapFromArray [["plate", _plate]],
    {
        params ["_records", "_args", "_success"];
        _args params ["_officer", "_plate"];
        if (!_success) exitWith {
            if (hasInterface && {_officer isEqualTo player}) then {
                [LLSTRING(Radio_LookupFailed), 4, _officer, 12] call ace_common_fnc_displayTextStructured;
            };
        };
        private _record = createHashMap;
        private _index = _records findIf {
            toUpper (_x getOrDefault ["plate", ""]) isEqualTo toUpper _plate
        };
        if (_index >= 0) then {
            _record = _records select _index;
        };
        [_officer, _plate, _record] call FUNC(showRadioVehicle);
    },
    [_officer, _plate],
    200
] call EFUNC(database,searchVehicles);
