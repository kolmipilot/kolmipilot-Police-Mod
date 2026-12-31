#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Updates wanted status and reason for a person in the police database.
 *
 * Arguments:
 * 0: Person ID <STRING>
 * 1: Is wanted <BOOL>
 * 2: Wanted reason <STRING> (Default: "")
 * 3: Callback code [[recordId, recordData], customArgs, success] <CODE> (Default: {})
 * 4: Custom arguments <ANY> (Default: [])
 *
 * Return Value:
 * None
 *
 * Example:
 * ["P_1001", true, "Armed robbery suspect"] call FUNC(setWantedStatus);
 *
 * Public: Yes
 */

params [
    ["_personId", "", [""]],
    ["_isWanted", true, [true]],
    ["_reason", "", [""]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];

[
    "persons",
    _personId,
    createHashMapFromArray [
        ["isWanted", _isWanted],
        ["wantedReason", ["", _reason] select _isWanted]
    ],
    _callback,
    _customArgs
] call FUNC(patchRecord)
