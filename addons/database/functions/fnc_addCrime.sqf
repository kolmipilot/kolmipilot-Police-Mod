#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Adds a crime record to a person in the police database.
 *
 * Arguments:
 * 0: Person ID <STRING>
 * 1: Crime title <STRING>
 * 2: Crime notes <STRING> (Default: "")
 * 3: Severity level (1-5) <NUMBER> (Default: 1)
 * 4: Callback code [[recordId, recordData], customArgs, success] <CODE> (Default: {})
 * 5: Custom arguments <ANY> (Default: [])
 *
 * Return Value:
 * None
 *
 * Example:
 * ["P_1001", "Speeding", "Caught at 120 km/h in 50 km/h zone", 1] call FUNC(addCrime);
 *
 * Public: Yes
 */

params [
    ["_personId", "", [""]],
    ["_crimeTitle", "", [""]],
    ["_notes", "", [""]],
    ["_severity", 1, [0]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];

if (_personId isEqualTo "" || _crimeTitle isEqualTo "") exitWith {};

[
    QGVAR(addCrimeServer),
    [player, _personId, _crimeTitle, _notes, _severity],
    _callback,
    _customArgs,
    ["", createHashMap]
] call FUNC(requestServer)
