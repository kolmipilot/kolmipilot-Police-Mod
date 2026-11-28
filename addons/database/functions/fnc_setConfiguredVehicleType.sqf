#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies the 3DEN vehicle type attribute on the server.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Vehicle type (0: civilian, 1: police, 2: ems) <NUMBER>
 *
 * Return Value:
 * Applied <BOOL>
 *
 * Public: No
 */

params [
    ["_vehicle", objNull, [objNull]],
    ["_typeNum", 0, [0]]
];
if (!isServer || {isNull _vehicle} || {_vehicle isKindOf "CAManBase"}) exitWith { false };

private _typeStr = switch (_typeNum) do {
    case 1: { "police" };
    case 2: { "ems" };
    default { "civilian" };
};

_vehicle setVariable [QGVAR(vehicleType), _typeStr, true];
_vehicle setVariable [QGVAR(isPolice), _typeStr isEqualTo "police", true];
_vehicle setVariable [QGVAR(isEMS), _typeStr isEqualTo "ems", true];

private _plate = _vehicle getVariable [QGVAR(plate), ""];
private _isWanted = _vehicle getVariable [QGVAR(isWanted), false];
private _wantedReason = _vehicle getVariable [QGVAR(wantedReason), ""];
private _notes = switch (_typeStr) do {
    case "police": { "Police Service Vehicle" };
    case "ems": { "EMS Service Vehicle" };
    default { "" };
};

[_vehicle, _plate, "", _isWanted, _wantedReason, _notes, _typeStr] call FUNC(registerVehicleServer);
true
