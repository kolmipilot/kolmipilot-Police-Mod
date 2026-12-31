#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Remembers which clients hold the current version of an incident.
 *
 * Arguments:
 * 0: Incident <HASHMAP>
 * 1: Client owner IDs <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_incident", "_owners"];
private _incidentId = _incident getOrDefault ["id", ""];
private _snapshot = GVAR(dispatchSnapshots) getOrDefault [_incidentId, []];
if (_snapshot isEqualTo []) then {
    _snapshot = [+_incident, []];
    GVAR(dispatchSnapshots) set [_incidentId, _snapshot];
};
{ (_snapshot select 1) pushBackUnique _x } forEach _owners;
