#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Decides how a person reacts when an officer stops them.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * "stop", "flee" or "attack" <STRING>
 *
 * Public: No
 */

params ["_person"];
private _profile = [_person] call FUNC(getCivilianProfileServer);
private _dangerous = _profile getOrDefault ["dangerous", 0];

// An offender without a record can lose their nerve before anyone checks them.
if ((_profile getOrDefault ["category", "clean"]) isEqualTo "unregistered" && {random 1 < _dangerous * 0.03}) exitWith { "flee" };

if (
    _dangerous < 7
    || {!(_profile getOrDefault ["isWanted", false])}
    || {!(_profile getOrDefault ["knowsWantedStatus", false])}
) exitWith { "stop" };

["flee", "attack"] select (_dangerous >= 10 && {random 2 < 1})
