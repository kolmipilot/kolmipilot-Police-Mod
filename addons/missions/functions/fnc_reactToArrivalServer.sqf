#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lets suspects run away when the first patrol arrives.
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
private _extra = (_mission get "data") getOrDefault ["extra", createHashMap];
private _fleeChance = _extra getOrDefault ["fleeChance", 0];
private _officer = [_mission get "center", -1, true] call EFUNC(common,findNearestPatrol);
{
    if (
        alive _x
        && {_x isKindOf "CAManBase"}
        && {random 1 < _fleeChance}
        && {!(_x getVariable [QEGVAR(interactions,stoppedForPolice), false])}
    ) then {
        ["flee", _x, _officer] call EFUNC(interactions,performActionServer);
    };
} forEach (_mission get "objects");
