#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates police encounter requests and dispatches server-authoritative AI behavior.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Requesting officer <OBJECT>
 * 2: Target <OBJECT>
 * 3: Request type ("stop"|"release"|"arrest"|"purpose") <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_target", objNull, [objNull]],
    ["_requestType", "", [""]]
];
if (!isServer || {isNull _officer} || {isNull _target} || {!alive _officer} || {!alive _target}) exitWith {};
if !([_senderOwner, _officer] call EFUNC(common,isValidSender)) exitWith {};
if (EGVAR(database,requirePoliceAuth) && {!([_officer] call EFUNC(common,isPolice))}) exitWith {};
private _observer = vehicle _officer;
private _maxDistance = [GVAR(maxStopDistanceInVehicle), GVAR(maxStopDistanceOnFoot)] select (_observer isEqualTo _officer);
if ((_observer distance _target) > _maxDistance) exitWith {};

switch (_requestType) do {
    case "stop": {
        if (_target getVariable [QGVAR(stoppedForPolice), false]) exitWith {};

        private _isPersonOnFoot = _target isKindOf "CAManBase"
            && {!(_target isKindOf "Animal")}
            && {vehicle _target isEqualTo _target};
        private _hasPersonDriver = _target isKindOf "AllVehicles"
            && {!(_target isKindOf "CAManBase")}
            && {!((driver _target) isKindOf "Animal")}
            && {(driver _target) isKindOf "CAManBase"}
            && {alive (driver _target)};
        if !(_isPersonOnFoot || _hasPersonDriver) exitWith {};

        private _personUnit = [_target] call FUNC(getEncounterPerson);
        if (isNull _personUnit || {isPlayer _personUnit}) exitWith {};
        if (_personUnit getVariable [QGVAR(escapeActive), false]) exitWith {};

        [[_personUnit] call FUNC(decideStopServer), _target, _officer] call FUNC(performActionServer);
    };
    case "arrest": {
        private _personUnit = [_target] call FUNC(getEncounterPerson);
        if (
            isNull _personUnit
            || {!(_personUnit isKindOf "CAManBase")}
            || {_personUnit isKindOf "Animal"}
            || {isPlayer _personUnit}
            || {_personUnit getVariable [QGVAR(escapeActive), false]}
            || {_personUnit getVariable [QGVAR(surrenderedForPolice), false]}
        ) exitWith {};

        [[_personUnit] call FUNC(decideArrestServer), _target, _officer] call FUNC(performActionServer);
    };
    case "release": {
        private _personUnit = [_target] call FUNC(getEncounterPerson);
        if (!isNull _personUnit && {_personUnit getVariable [QGVAR(escapeActive), false]}) exitWith {};
        if !(_target getVariable [QGVAR(stoppedForPolice), false]) exitWith {};

        ["release", _target, _officer] call FUNC(performActionServer);
    };
    case "purpose": {
        private _personUnit = [_target] call FUNC(getEncounterPerson);
        if (
            isNull _personUnit
            || {!(_personUnit isKindOf "CAManBase")}
            || {_personUnit isKindOf "Animal"}
            || {isPlayer _personUnit}
        ) exitWith {};

        private _profile = [_personUnit] call FUNC(getCivilianProfileServer);
        private _purpose = _profile getOrDefault ["purpose", "unclear"];
        [QGVAR(purposeResponse), [_personUnit, _purpose], _officer] call CBA_fnc_targetEvent;
    };
};
