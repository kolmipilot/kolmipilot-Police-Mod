#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Checks whether a unit has the server-assigned dispatcher role.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Whether the unit is a dispatcher <BOOL>
 *
 * Public: Yes
 */

params [["_unit", objNull, [objNull]]];
if (isNull _unit) exitWith { false };

if (isServer) exitWith {
    _unit in (missionNamespace getVariable [QGVAR(dispatcherUnits), []])
};

_unit getVariable [QGVAR(isDispatcher), false]
