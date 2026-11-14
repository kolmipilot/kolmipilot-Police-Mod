#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies a server-approved stop, release, flight, or surrender response on the AI's local machine.
 *
 * Arguments:
 * 0: Action <STRING>
 * 1: Target <OBJECT>
 * 2: Danger rating <NUMBER> (Default: 1)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_action", "", [""]],
    ["_target", objNull, [objNull]],
    ["_dangerous", 1, [0]],
    ["_officer", objNull, [objNull]]
];
if (isNull _target || {!local _target} || {!alive _target}) exitWith {};

private _personUnit = if (_target isKindOf "CAManBase") then {
    _target
} else {
    driver _target
};
if (
    _action in ["stop", "release", "surrender"]
    && {!isNull _personUnit}
    && {_personUnit getVariable [QGVAR(escapeActive), false]}
) exitWith {};

switch (_action) do {
    case "stop": {
        if (_target isKindOf "CAManBase") then {
            if (!isPlayer _target) then {
                doStop _target;
            };
        } else {
            private _driver = driver _target;
            if (!isNull _driver && {!isPlayer _driver} && {local _driver}) then {
                doStop _driver;
            };
        };
    };
    case "release": {
        if (isNull _personUnit || {isPlayer _personUnit} || {!local _personUnit}) exitWith {};

        if (!isNil "ace_captives_fnc_setSurrendered") then {
            ["ace_captives_setSurrendered", [_personUnit, false], _personUnit] call CBA_fnc_targetEvent;
        };
        _personUnit enableAI "PATH";
        _personUnit setBehaviour "SAFE";
        _personUnit setSpeedMode "LIMITED";
        _personUnit doFollow (leader group _personUnit);

        private _destination = if (_target isKindOf "CAManBase") then {
            _personUnit getPos [15, getDir _personUnit]
        } else {
            _target getPos [50, getDir _target]
        };
        _personUnit doMove _destination;
    };
    case "flee": {
        if (_target isKindOf "CAManBase" && {!isPlayer _target}) then {
            [_target, _dangerous, false, _officer] call FUNC(startEscape);
        };
    };
    case "attack": {
        if (_target isKindOf "CAManBase" && {!isPlayer _target}) then {
            [_target, _dangerous, true, _officer] call FUNC(startEscape);
        };
    };
    case "surrender": {
        [_target] call FUNC(surrenderUnit);
    };
};
