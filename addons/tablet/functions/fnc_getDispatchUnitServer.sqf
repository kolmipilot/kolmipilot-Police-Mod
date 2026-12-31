#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Finds the police or EMS player with the given record.
 *
 * Arguments:
 * 0: Person record ID <STRING>
 *
 * Return Value:
 * Unit, or objNull <OBJECT>
 *
 * Public: No
 */

params [["_personId", "", [""]]];
private _personRecord = ["persons", _personId] call EFUNC(database,getRecordServer);
private _recordIsPolice = _personRecord getOrDefault ["isPolice", false];
private _recordIsEMS = _personRecord getOrDefault ["isEMS", false];
if (count _personRecord == 0 || {!_recordIsPolice && {!_recordIsEMS}}) exitWith { objNull };
private _candidate = objectFromNetId (_personRecord getOrDefault ["netId", ""]);
if (
    isNull _candidate
    || {!isPlayer _candidate}
    || {!alive _candidate}
    || {!((_recordIsPolice && {[_candidate] call EFUNC(common,isPolice)}) || {_recordIsEMS && {[_candidate] call EFUNC(common,isEMS)}})}
    || {_candidate getVariable [QEGVAR(database,personId), ""] != _personId}
) exitWith { objNull };
_candidate
