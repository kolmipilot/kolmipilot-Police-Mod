#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Asks the server for a vehicle's record, creating it when encounter registration is enabled.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Known plate <STRING>
 * 2: Callback code [[vehicleId, record], customArgs, success] <CODE>
 * 3: Custom arguments <ANY>
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Public: No
 */

params [
    ["_vehicle", objNull, [objNull]],
    ["_plate", "", [""]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];
if (isNull _vehicle) exitWith { "" };

[
    QGVAR(registerVehicleServer),
    [player, _vehicle, _plate],
    _callback,
    _customArgs,
    ["", createHashMap]
] call FUNC(requestServer)
