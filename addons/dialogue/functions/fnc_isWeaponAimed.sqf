#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks if an officer holds a raised weapon.
 *
 * Arguments:
 * 0: Officer <OBJECT>
 *
 * Return Value:
 * Weapon is raised <BOOL>
 *
 * Public: No
 */

params ["_officer"];
currentWeapon _officer isNotEqualTo ""
    && {isNull objectParent _officer}
    && {"sras" in toLower animationState _officer}
