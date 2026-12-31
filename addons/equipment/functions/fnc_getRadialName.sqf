#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns the weapon name without characters that would break structured text.
 *
 * Arguments:
 * 0: Weapon class <STRING>
 *
 * Return Value:
 * Name <STRING>
 *
 * Public: No
 */

params ["_weaponClass"];
private _name = getText (configFile >> "CfgWeapons" >> _weaponClass >> "displayName");
if (_name isEqualTo "") then { _name = _weaponClass };
(_name splitString "<>&") joinString ""
