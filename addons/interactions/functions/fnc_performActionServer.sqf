#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Sends an encounter action to the machine that controls the person.
 *
 * Arguments:
 * 0: Action: "stop", "release", "surrender", "flee" or "attack" <STRING>
 * 1: Person or vehicle <OBJECT>
 * 2: Officer <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_action", "", [""]],
    ["_target", objNull, [objNull]],
    ["_officer", objNull, [objNull]]
];
if (!isServer || {isNull _target}) exitWith {};

private _person = [_target] call FUNC(getEncounterPerson);
switch (_action) do {
    case "stop": {
        _target setVariable [QGVAR(stoppedForPolice), true, true];
    };
    case "release": {
        _target setVariable [QGVAR(stoppedForPolice), false, true];
        if (!isNull _person) then {
            _person setVariable [QGVAR(escapeActive), false, true];
            _person setVariable [QGVAR(surrenderedForPolice), false, true];
        };
    };
    case "flee";
    case "attack": {
        _target setVariable [QGVAR(stoppedForPolice), false, true];
        if (!isNull objectParent _person) then {
            (objectParent _person) setVariable [QGVAR(stoppedForPolice), false, true];
        };
        _target = _person;
    };
    case "surrender": {
        _target = _person;
    };
};
if (isNull _target) exitWith {};

private _dangerous = if (_action in ["flee", "attack"]) then {
    ([_person] call FUNC(getCivilianProfileServer)) getOrDefault ["dangerous", 0]
} else {
    0
};
[QGVAR(applyEncounterAction), [_action, _target, _dangerous, _officer], _target] call CBA_fnc_targetEvent;
[QGVAR(encounterAction), [_action, _person, _officer]] call CBA_fnc_localEvent;
