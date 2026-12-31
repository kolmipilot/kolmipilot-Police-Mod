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

private _source = _incident getOrDefault ["source", ""];
private _assigned = _incident getOrDefault ["assignedUnits", []];
private _responders = _incident getOrDefault ["respondingUnits", []];
private _assignedEMS = _incident getOrDefault ["assignedEMSUnits", []];
private _respondingEMS = _incident getOrDefault ["respondingEMSUnits", []];
private _emsRequested = _incident getOrDefault ["emsRequested", false];
private _creatorId = _incident getOrDefault ["createdBy", ""];
private _recipients = allPlayers;
if (!isMultiplayer && {hasInterface} && {!isNull player}) then {
    _recipients pushBackUnique player;
};
{
    private _unit = _x;
    if (alive _unit) then {
        private _personId = _unit getVariable [QEGVAR(database,personId), ""];
        private _isDispatcher = [_unit] call EFUNC(database,isDispatcher);
        private _isPolice = [_unit] call EFUNC(common,isPolice);
        private _isEMS = [_unit] call EFUNC(common,isEMS);
        private _visibleToPolice = _isPolice && {
            _source in ["dispatcher", "zeus", "system"]
            || GVAR(sharePoliceIncidents)
            || {_personId in _assigned}
            || {_personId in _responders}
            || _personId isEqualTo _creatorId
        };
        private _visibleToEMS = _isEMS && {
            _emsRequested
            || {_personId in _assignedEMS}
            || {_personId in _respondingEMS}
        };
        if (_isDispatcher || _visibleToPolice || _visibleToEMS) then {
            #ifdef DEBUG_MODE_FULL
            private _incidentId = _incident getOrDefault ["id", ""];
            TRACE_2("Sending incident update: id=%1 recipient=%2",_incidentId,_unit);
            #endif
            [
                QGVAR(dispatchUpdate),
                [_incident],
                _unit
            ] call CBA_fnc_targetEvent;
        };
    };
} forEach _recipients;
