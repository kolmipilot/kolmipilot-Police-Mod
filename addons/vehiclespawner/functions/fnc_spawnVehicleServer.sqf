#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Spawns a copy of the selected template at the module, copying its cargo and customization.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Vehicle template <OBJECT>
 *
 * Return Value:
 * Spawned vehicle, or objNull if creation failed <OBJECT>
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_template", objNull, [objNull]]
];
if (!isServer || {isNull _logic} || {isNull _template} || {!(_template isKindOf "Car")}) exitWith {
    objNull
};

private _previousVehicle = _logic getVariable [QGVAR(lastSpawnedVehicle), objNull];
if (!isNull _previousVehicle && {_previousVehicle distance2D _logic <= 2}) then {
    deleteVehicle _previousVehicle;
};

private _vehicle = createVehicle [typeOf _template, getPosATL _logic, [], 0, "NONE"];
if (isNull _vehicle) exitWith {
    diag_log format ["[kolmip] Failed to spawn vehicle template %1.", typeOf _template];
    objNull
};

_vehicle setDir getDir _logic;
_vehicle setPosATL getPosATL _logic;

private _customization = [_template] call BIS_fnc_getVehicleCustomization;
if (_customization isEqualType [] && {count _customization >= 2}) then {
    [_vehicle, _customization param [0, []], _customization param [1, []], true] call BIS_fnc_initVehicle;
} else {
    diag_log format ["[kolmip] Could not read customization from vehicle template %1.", typeOf _template];
};

clearWeaponCargoGlobal _vehicle;
clearMagazineCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;

private _weaponCargo = getWeaponCargo _template;
{
    _vehicle addWeaponCargoGlobal [_x, (_weaponCargo select 1) # _forEachIndex];
} forEach (_weaponCargo select 0);

private _magazineCargo = getMagazineCargo _template;
{
    _vehicle addMagazineCargoGlobal [_x, (_magazineCargo select 1) # _forEachIndex];
} forEach (_magazineCargo select 0);

private _itemCargo = getItemCargo _template;
{
    _vehicle addItemCargoGlobal [_x, (_itemCargo select 1) # _forEachIndex];
} forEach (_itemCargo select 0);

private _backpackCargo = getBackpackCargo _template;
{
    _vehicle addBackpackCargoGlobal [_x, (_backpackCargo select 1) # _forEachIndex];
} forEach (_backpackCargo select 0);

_logic setVariable [QGVAR(lastSpawnedVehicle), _vehicle];
_vehicle
