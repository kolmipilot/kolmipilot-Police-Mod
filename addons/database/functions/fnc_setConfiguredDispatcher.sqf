#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies a mission-maker dispatcher assignment and updates the person record.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Is dispatcher <BOOL>
 *
 * Return Value:
 * Whether the role update was applied <BOOL>
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_isDispatcher", false, [false]]
];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")}) exitWith { false };

private _dispatchers = missionNamespace getVariable [QGVAR(dispatcherUnits), []];
if (_isDispatcher) then {
    _dispatchers pushBackUnique _unit;
} else {
    _dispatchers = _dispatchers - [_unit];
};
missionNamespace setVariable [QGVAR(dispatcherUnits), _dispatchers];
_unit setVariable [QGVAR(isDispatcher), _isDispatcher, true];

if (_isDispatcher) exitWith {
    [_unit, 0] call FUNC(registerConfiguredPerson)
};

private _personId = _unit getVariable [QGVAR(personId), ""];
if (_personId isEqualTo "") exitWith { true };
private _person = ["persons", _personId] call FUNC(getRecordServer);
if (count _person == 0) exitWith { true };

_person set ["isDispatcher", false];
private _result = ["persons", _person] call FUNC(setRecordServer);
if (_result select 0) then {
    [QGVAR(recordChanged), ["persons", _personId, "save"]] call CBA_fnc_globalEvent;
    [QGVAR(personRoleChanged), [_unit]] call CBA_fnc_globalEvent;
};
_result select 0
