#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Makes the gang members mortal and mobile when the police arrive.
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
{
    if (alive _x && {_x isKindOf "CAManBase"}) then {
        [QGVAR(activateGangMember), [_x], _x] call CBA_fnc_targetEvent;
    };
} forEach (_mission get "objects");
