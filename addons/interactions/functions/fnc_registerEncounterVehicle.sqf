#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers an encountered vehicle and assigns its driver as owner when available.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Show registration result <BOOL> (Default: true)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_vehicle", objNull, [objNull]],
    ["_showResult", true, [true]]
];
if (isNull _vehicle || {!alive _vehicle}) exitWith {};
if (EGVAR(database,requirePoliceAuth) && {!([player] call EFUNC(common,isPolice))}) exitWith {};

[
    _vehicle,
    [_vehicle] call FUNC(getVehiclePlate),
    {
        params ["_result", "_args", "_success"];
        _args params ["_showResult"];
        if (!_showResult) exitWith {};
        if (_success) exitWith {
            [QGVAR(showEncounterVehicleRecord), [_result select 1]] call CBA_fnc_localEvent;
        };
        private _message = [LLSTRING(Msg_VehicleNotRegistered), LLSTRING(Msg_VehicleRegistrationFailed)] select EGVAR(database,enableEncounterRegistration);
        [format ["<t color='#ffcc66'>%1</t>", _message], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
    },
    [_showResult]
] call EFUNC(database,registerVehicle);
