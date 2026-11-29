#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Accepts an assignment or joins a visible incident and requests a task.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (GVAR(selectedDispatchIncident) isEqualTo "") exitWith {};
private _incidentIndex = GVAR(dispatchIncidents) findIf {(_x getOrDefault ["id", ""]) isEqualTo GVAR(selectedDispatchIncident)};
private _incident = if (_incidentIndex >= 0) then {GVAR(dispatchIncidents) select _incidentIndex} else {createHashMap};
private _personId = player getVariable [QEGVAR(database,personId), ""];
private _canRespondAsEMS = [player] call EFUNC(common,isEMS)
    && {
        (_incident getOrDefault ["emsRequested", false])
        || {_personId in (_incident getOrDefault ["assignedEMSUnits", []])}
    };
private _action = ["join", "joinEMS"] select _canRespondAsEMS;
[QGVAR(dispatchRequestServer), [clientOwner, player, _action, GVAR(selectedDispatchIncident)]] call CBA_fnc_serverEvent;
[LLSTRING(Dispatch_JoinSent), "info"] call FUNC(setStatus);
