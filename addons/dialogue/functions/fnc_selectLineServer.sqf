#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Picks a random line from a dialogue pack.
 *
 * Arguments:
 * 0: Line group <STRING>
 *
 * Return Value:
 * Stringtable key <STRING>
 *
 * Public: No
 */

params ["_group"];
selectRandom (GVAR(lines) getOrDefault [_group, [""]])
