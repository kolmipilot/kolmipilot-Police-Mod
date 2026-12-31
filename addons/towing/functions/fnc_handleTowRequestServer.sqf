#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks a tow request, locks the vehicle and starts the wait for the tow truck.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Officer <OBJECT>
 * 2: Vehicle <OBJECT>
 * 3: Reason ID <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]],
    ["_reasonId", "", [""]]
];
private _index = GVAR(reasons) findIf { (_x select 0) isEqualTo _reasonId };
if (
    _index == -1
    || {!([_senderOwner, _officer] call EFUNC(common,isValidSender))}
    || {!([_officer, _vehicle] call FUNC(canTow))}
) exitWith {};

_vehicle setVariable [QGVAR(isPending), true, true];
private _oldLock = locked _vehicle;
[QGVAR(setLock), [_vehicle, 2], _vehicle] call CBA_fnc_targetEvent;
[QGVAR(message), [LSTRING(Msg_Ordered), [str round GVAR(delay)]], _officer] call CBA_fnc_targetEvent;

[{
    params ["_vehicle", "_officer", "_officerName", "_reason", "_oldLock"];
    if (isNull _vehicle) exitWith {};
    _vehicle setVariable [QGVAR(isPending), nil, true];

    // Somebody got in before the lock reached the vehicle.
    if (crew _vehicle isNotEqualTo []) exitWith {
        [QGVAR(setLock), [_vehicle, _oldLock], _vehicle] call CBA_fnc_targetEvent;
        if (!isNull _officer) then { [QGVAR(message), [LSTRING(Msg_Cancelled)], _officer] call CBA_fnc_targetEvent };
    };
    [_vehicle, _officer, _officerName, _reason] call FUNC(towVehicleServer);
}, [_vehicle, _officer, name _officer, GVAR(reasons) select _index select 1, _oldLock], GVAR(delay)] call CBA_fnc_waitAndExecute;
