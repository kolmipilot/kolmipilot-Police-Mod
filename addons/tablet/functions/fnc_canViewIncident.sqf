#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks on the server whether a unit's role gives access to an incident.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Incident <HASHMAP>
 *
 * Return Value:
 * Visible <BOOL>
 *
 * Public: No
 */

params ["_unit", "_incident"];

if ([_unit] call EFUNC(database,isDispatcher)) exitWith { true };

private _personId = _unit getVariable [QEGVAR(database,personId), ""];
private _isMember = {
    _personId isNotEqualTo "" && {_personId in (_incident getOrDefault [_this, []])}
};

(([_unit] call EFUNC(common,isPolice)) && {
    (_incident getOrDefault ["source", ""]) in ["dispatcher", "zeus", "system"]
    || {GVAR(sharePoliceIncidents)}
    || {"assignedUnits" call _isMember}
    || {"respondingUnits" call _isMember}
    || {_personId isNotEqualTo "" && {(_incident getOrDefault ["createdBy", ""]) isEqualTo _personId}}
})
|| {([_unit] call EFUNC(common,isEMS)) && {
    (_incident getOrDefault ["emsRequested", false])
    || {"assignedEMSUnits" call _isMember}
    || {"respondingEMSUnits" call _isMember}
}}
