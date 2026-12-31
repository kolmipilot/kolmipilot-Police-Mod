#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Asks the server for a person's record, creating it when encounter registration is enabled.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Callback code [[recordId, recordData], customArgs, success] <CODE> (Default: {})
 * 2: Custom arguments <ANY> (Default: [])
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];

if (isNull _unit || {!(_unit isKindOf "CAManBase")}) exitWith { "" };

[
    QGVAR(registerUnitServer),
    [player, _unit],
    _callback,
    _customArgs,
    ["", createHashMap]
] call FUNC(requestServer)
