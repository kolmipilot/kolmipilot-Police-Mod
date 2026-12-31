#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Plays argument gestures until an officer stops one of the people.
 *
 * Arguments:
 * 0: Mission ID <STRING>
 * 1: Mission <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["", "_mission"];
private _people = (_mission get "objects") select { alive _x };
if (
    count _people < 2
    || {_people findIf {
        _x getVariable [QEGVAR(interactions,stoppedForPolice), false]
        || {_x getVariable [QEGVAR(interactions,escapeActive), false]}
        || {_x getVariable [QEGVAR(interactions,calmed), false]}
    } != -1}
) exitWith {};

if (random 1 < 0.6) then {
    private _unit = selectRandom _people;
    [QGVAR(playGesture), [_unit, selectRandom ["gestureNo", "gesturePoint", "gestureHi", "gestureYes"]], _unit] call CBA_fnc_targetEvent;
};
