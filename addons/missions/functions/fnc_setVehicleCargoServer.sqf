#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Replaces the inventory of a vehicle with saved contents.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: [weapons, magazines, items, backpacks] as returned by the get...Cargo commands <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_vehicle", "_cargo"];
_cargo params ["_weapons", "_magazines", "_items", "_backpacks"];

clearWeaponCargoGlobal _vehicle;
clearMagazineCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;
{ _vehicle addWeaponCargoGlobal [_x, (_weapons select 1) select _forEachIndex] } forEach (_weapons select 0);
{ _vehicle addMagazineCargoGlobal [_x, (_magazines select 1) select _forEachIndex] } forEach (_magazines select 0);
{ _vehicle addItemCargoGlobal [_x, (_items select 1) select _forEachIndex] } forEach (_items select 0);
{ _vehicle addBackpackCargoGlobal [_x, (_backpacks select 1) select _forEachIndex] } forEach (_backpacks select 0);
