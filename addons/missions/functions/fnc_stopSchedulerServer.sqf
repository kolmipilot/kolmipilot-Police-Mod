#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Stops the server-side dynamic mission scheduler PFH if currently running.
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
if (isNil QGVAR(schedulerPFH) || {GVAR(schedulerPFH) < 0}) exitWith {};

[GVAR(schedulerPFH)] call CBA_fnc_removePerFrameHandler;
GVAR(schedulerPFH) = -1;

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    ["Stopped mission scheduler"] call FUNC(log);
};
