#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns a mission setting. Values set by a Mission Director module replace the CBA setting.
 *
 * Arguments:
 * 0: Setting name without prefix <STRING>
 * 1: Default value <ANY>
 *
 * Return Value:
 * Setting value <ANY>
 *
 * Public: No
 */

params ["_name", "_default"];
if (_name in GVAR(directorSettings)) exitWith { GVAR(directorSettings) get _name };
missionNamespace getVariable [format ["%1_%2", QUOTE(ADDON), _name], _default]
