#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Calls EMS to a dispatch incident.
 *
 * Arguments:
 * 0: Requesting unit <OBJECT>
 * 1: Incident ID <STRING>
 * 2: Unit is police <BOOL>
 * 3: Unit is a dispatcher <BOOL>
 *
 * Return Value:
 * Success and response code <ARRAY>
 *
 * Public: No
 */

params ["_unit", "_data", "_isPolice", "_isDispatcher"];
if (!(_isDispatcher || _isPolice) || {!(_data isEqualType "")}) exitWith {
    [false, "unauthorized"]
};
private _incident = ["incidents", _data] call EFUNC(database,getRecordServer);
private _personId = _unit getVariable [QEGVAR(database,personId), ""];
private _respondingUnits = _incident getOrDefault ["respondingUnits", []];
if (
    count _incident == 0
    || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
    || {!_isDispatcher && {!(_personId in _respondingUnits)}}
) exitWith {
    [false, "not_responder"]
};
if (_incident getOrDefault ["emsRequested", false]) exitWith {
    [false, "ems_already_requested"]
};

_incident set ["emsRequested", true];
_incident set ["emsStatus", "Requested"];
private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
if !(_saveResult select 0) exitWith {
    [false, "save_failed"]
};
[_incident] call FUNC(updateDispatchIncidentServer);
{
    if (alive _x && {[_x] call EFUNC(common,isEMS)}) then {
        [
            QGVAR(dispatchNotification),
            [_incident getOrDefault ["id", ""], _incident getOrDefault ["title", ""], _incident getOrDefault ["description", ""], "ems_requested"],
            _x
        ] call CBA_fnc_targetEvent;
    };
} forEach allPlayers;
[true, "ems_requested"]
