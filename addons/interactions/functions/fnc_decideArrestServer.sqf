#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Decides how a person reacts to an arrest.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * "surrender", "flee" or "attack" <STRING>
 *
 * Public: No
 */

params ["_person"];
private _dangerous = ([_person] call FUNC(getCivilianProfileServer)) getOrDefault ["dangerous", 0];

if (_dangerous <= 0) exitWith { "surrender" };
if (_dangerous >= 10 && {random 2 < 1}) exitWith { "attack" };
["surrender", "flee"] select (random 10 < _dangerous)
