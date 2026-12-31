#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Gives a towed vehicle back and updates its record.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Officer <OBJECT>
 * 2: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]]
];
if (
    !([_senderOwner, _officer] call EFUNC(common,isValidSender))
    || {!([_officer] call EFUNC(interactions,canUsePoliceActions))}
    || {!(_vehicle getVariable [QGVAR(isTowed), false])}
    || {_officer distance _vehicle > (TOW_DISTANCE + sizeOf typeOf _vehicle / 2)}
) exitWith {};

_vehicle setVariable [QGVAR(isTowed), nil, true];
[QGVAR(setLock), [_vehicle, 0], _vehicle] call CBA_fnc_targetEvent;
["vehicles", _vehicle getVariable [QEGVAR(database,vehicleId), ""], createHashMapFromArray [["isTowed", false]], true] call EFUNC(database,patchRecordServer);
[QGVAR(message), [LSTRING(Msg_Released)], _officer] call CBA_fnc_targetEvent;
