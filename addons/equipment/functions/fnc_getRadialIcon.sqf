#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns the wheel icon that fits the weapon.
 *
 * Arguments:
 * 0: Weapon class <STRING>
 *
 * Return Value:
 * Path of the icon <STRING>
 *
 * Public: No
 */

params ["_weaponClass"];
private _config = configFile >> "CfgWeapons" >> _weaponClass;
private _name = toLowerANSI (_weaponClass + " " + getText (_config >> "displayName"));

// Police equipment is a normal handgun in the config, so only the name tells it apart.
private _icon = "";
{
    _x params ["_words", "_wordIcon"];
    if (_words findIf { _x in _name } != -1) exitWith { _icon = _wordIcon };
} forEach [
    [["taser", "x26", "stungun"], "taser"],
    [["baton", "tonfa", "nightstick", "police_bat", "police bat"], "baton"],
    [["knife", "bayonet", "machete"], "knife"],
    [["revolver", "zubr", "pistol_heavy_02"], "revolver"]
];

if (_icon isEqualTo "") then {
    _icon = switch ((_weaponClass call BIS_fnc_itemType) param [1, ""]) do {
        case "Handgun": { "pistol" };
        case "SubmachineGun": { "smg" };
        case "Shotgun": { "shotgun" };
        case "SniperRifle": { "sniper" };
        case "MachineGun": { "machinegun" };
        default {
            switch (getNumber (_config >> "type")) do {
                case TYPE_WEAPON_HANDGUN: { "pistol" };
                case TYPE_WEAPON_SECONDARY: { "launcher" };
                default { "rifle" };
            }
        };
    };
};
format [QPATHTOF(data\icon_%1_ca.paa), _icon]
