#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Closes an incident without an officer, for example after a timeout.
 *
 * Arguments:
 * 0: Incident ID <STRING>
 * 1: Closing reason, text or stringtable key <STRING>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Public: No
 */

params [["_incidentId", "", [""]], ["_reason", "", [""]]];
if (!isServer) exitWith { false };

private _result = ["incidents", _incidentId, createHashMapFromArray [
    ["status", "Completed"],
    ["closingReason", _reason]
]] call EFUNC(database,patchRecordServer);
if !(_result select 0) exitWith { false };
[_result select 1] call FUNC(updateDispatchIncidentServer);
true
