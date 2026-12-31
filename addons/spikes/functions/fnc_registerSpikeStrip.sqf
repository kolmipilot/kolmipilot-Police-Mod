#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds a strip to this machine's list and starts the hit monitor. Runs on every machine.
 *
 * Arguments:
 * 0: Spike strip <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_spike", objNull, [objNull]]];
if (isNull _spike) exitWith {};

GVAR(activeSpikes) pushBackUnique _spike;
if (GVAR(monitorHandle) == -1 && {isServer || hasInterface}) then {
    GVAR(monitorHandle) = [LINKFUNC(monitorSpikes), MONITOR_INTERVAL, []] call CBA_fnc_addPerFrameHandler;
};
