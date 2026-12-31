#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Synchronizes incident changes only to eligible police, EMS, and dispatchers.
 *
 * Arguments:
 * 0: Incident record <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_incident", createHashMap, [createHashMap]]];
if (!isServer || {count _incident == 0}) exitWith {};

private _incidentId = _incident getOrDefault ["id", ""];
private _snapshot = GVAR(dispatchSnapshots) getOrDefault [_incidentId, [createHashMap, []]];
_snapshot params ["_previous", "_knownOwners"];

private _changes = createHashMap;
{
    if !(_x in _previous && {(_previous get _x) isEqualTo _y}) then {
        _changes set [_x, _y];
    };
} forEach _incident;

private _fullOwners = [];
private _deltaOwners = [];
private _recipients = [allPlayers, [player]] select (!isMultiplayer);
{
    if (alive _x && {[_x, _incident] call FUNC(canViewIncident)}) then {
        private _owner = [_x] call EFUNC(common,getOwner);
        if (_owner in _knownOwners) then {
            _deltaOwners pushBackUnique _owner;
        } else {
            _fullOwners pushBackUnique _owner;
        };
    };
} forEach _recipients;

{
    [QGVAR(dispatchUpdate), [_incidentId, _incident, true], _x] call CBA_fnc_ownerEvent;
} forEach _fullOwners;
if (count _changes > 0) then {
    {
        [QGVAR(dispatchUpdate), [_incidentId, _changes, false], _x] call CBA_fnc_ownerEvent;
    } forEach _deltaOwners;
};

// A client that missed this update gets the full incident next time.
GVAR(dispatchSnapshots) set [_incidentId, [+_incident, _fullOwners + _deltaOwners]];

if ((_previous getOrDefault ["status", ""]) isNotEqualTo (_incident getOrDefault ["status", ""])) then {
    [QGVAR(incidentStatusChanged), [_incidentId, _incident]] call CBA_fnc_localEvent;
};
