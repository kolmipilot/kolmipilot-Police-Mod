#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves database identity and dispatcher role to a respawned unit.
 *
 * Arguments:
 * 0: New unit <OBJECT>
 * 1: Old unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_newUnit", objNull, [objNull]],
    ["_oldUnit", objNull, [objNull]]
];
if (!isServer || {isNull _newUnit} || {_newUnit isEqualTo _oldUnit}) exitWith {};

private _personId = _oldUnit getVariable [QGVAR(personId), _newUnit getVariable [QGVAR(personId), ""]];
{
    private _value = _oldUnit getVariable _x;
    if (!isNil "_value") then {
        _newUnit setVariable [_x, _value];
    };
} forEach [
    QGVAR(cachedIdentityName), QGVAR(cachedIdentityUid), QGVAR(isWanted), QGVAR(wantedReason),
    QGVAR(dangerLevel), QGVAR(personRole), QGVAR(personStatus), QGVAR(personStatusValue)
];

[_newUnit, _oldUnit] call EFUNC(common,transferRoles);
private _dispatchers = missionNamespace getVariable [QGVAR(dispatcherUnits), []];
if (_oldUnit in _dispatchers) then {
    _dispatchers = _dispatchers - [_oldUnit, objNull];
    _dispatchers pushBackUnique _newUnit;
    missionNamespace setVariable [QGVAR(dispatcherUnits), _dispatchers];
    _oldUnit setVariable [QGVAR(isDispatcher), false, true];
    _newUnit setVariable [QGVAR(isDispatcher), true, true];
};

if (_personId isEqualTo "") exitWith {};
_oldUnit setVariable [QGVAR(personId), nil, true];
_newUnit setVariable [QGVAR(personId), _personId, true];

private _record = ["persons", _personId] call FUNC(getRecordServer);
if (count _record == 0) exitWith {};
["persons", _personId, createHashMapFromArray [["netId", netId _newUnit]]] call FUNC(patchRecordServer);
{
    _newUnit setVariable [format ["%1_%2", QUOTE(ADDON), _x], _record getOrDefault [_x, false], true];
} forEach ["drivingLicense", "gunLicense"];
[QGVAR(personRoleChanged), [_newUnit]] call CBA_fnc_localEvent;
