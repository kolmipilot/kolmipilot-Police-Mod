#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Refills ammunition while the gangs wait for the police.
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
if (_mission get "arrived") exitWith {};
{
    private _magazine = _x getVariable [QGVAR(magazine), ""];
    if (alive _x && {_magazine isNotEqualTo ""} && {!(_magazine in magazines _x)}) then {
        _x addMagazineGlobal _magazine;
    };
} forEach (_mission get "objects");
