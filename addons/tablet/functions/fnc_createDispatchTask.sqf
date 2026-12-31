#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Creates and activates a local Arma task after the unit accepts or joins an incident.
 *
 * Arguments:
 * 0: Incident <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_incident", createHashMap, [createHashMap]]];
if (!hasInterface || {count _incident == 0}) exitWith {};
private _incidentId = _incident getOrDefault ["id", ""];
if (_incidentId isEqualTo "") exitWith {};
[_incident] call FUNC(localizeIncident);

private _tasks = player getVariable [QGVAR(dispatchTasks), createHashMap];
private _task = _tasks getOrDefault [_incidentId, taskNull];
if (isNull _task) then {
    private _title = _incident getOrDefault ["title", LLSTRING(Task_IncidentTitle)];
    _task = player createSimpleTask [_title];
    _task setSimpleTaskDescription [
        _incident getOrDefault ["description", ""],
        _title,
        LLSTRING(Task_Destination)
    ];
    private _position = _incident getOrDefault ["position", []];
    if (count _position >= 2) then {
        _task setSimpleTaskDestination [_position select 0, _position select 1, 0];
    };
    _tasks set [_incidentId, _task];
    player setVariable [QGVAR(dispatchTasks), _tasks];
};
player setCurrentTask _task;
