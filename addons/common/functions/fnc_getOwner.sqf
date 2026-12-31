#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns the owner ID of a unit on the server. Also valid in single player, where the engine returns 0.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Owner ID <NUMBER>
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (local _unit) then { 2 } else { owner _unit }
