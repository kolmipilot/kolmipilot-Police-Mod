#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Starts the server-side dynamic mission scheduler PFH if not already running.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer) exitWith {};
if (!isNil QGVAR(schedulerPFH) && {GVAR(schedulerPFH) >= 0}) exitWith {};

GVAR(schedulerPFH) = [{
    call FUNC(monitorMissionsServer);
    call FUNC(schedulerTickServer);
}, SCHEDULER_INTERVAL, []] call CBA_fnc_addPerFrameHandler;

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format ["Started mission scheduler (interval=%1s)", SCHEDULER_INTERVAL]] call FUNC(log);
};
