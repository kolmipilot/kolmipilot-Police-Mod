#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Spawns a civilian vehicle with a driver from the spawner's templates and assigns an infinite loop route.
 *
 * Arguments:
 * 0: Spawner ID <STRING>
 *
 * Return Value:
 * Spawned vehicle, or objNull if skipped/failed <OBJECT>
 *
 * Public: No
 */

params [["_spawnerId", "", [""]]];
if (!isServer || {_spawnerId isEqualTo ""} || {isNil QGVAR(spawners)}) exitWith {objNull};

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0 || {!(_spawner getOrDefault ["isActive", false])}) exitWith {objNull};

private _activeVehicles = _spawner get "activeVehicles";
private _limit = _spawner getOrDefault ["vehicleCount", 0];
if (count _activeVehicles >= _limit) exitWith {objNull};

private _vehicleTemplates = _spawner getOrDefault ["vehicleTemplates", []];
if (_vehicleTemplates isEqualTo []) exitWith {objNull};

private _vehTemplate = selectRandom _vehicleTemplates;
_vehTemplate params ["_vehClass", "_customization", "_cargo"];

private _driverTemplates = _spawner getOrDefault ["driverTemplates", []];
private _driverClass = "";
private _driverLoadout = [];
private _driverDefaultLoadout = [];

if (_driverTemplates isNotEqualTo []) then {
    private _driverTemplate = selectRandom _driverTemplates;
    _driverClass = _driverTemplate select 0;
    _driverLoadout = _driverTemplate select 1;
    _driverDefaultLoadout = _driverTemplate select 2;
} else {
    private _cfgCrew = getText (configFile >> "CfgVehicles" >> _vehClass >> "crew");
    if (
        _cfgCrew isNotEqualTo ""
        && {isClass (configFile >> "CfgVehicles" >> _cfgCrew)}
        && {_cfgCrew isKindOf "CAManBase"}
        && {getNumber (configFile >> "CfgVehicles" >> _cfgCrew >> "side") == 3}
    ) then {
        _driverClass = _cfgCrew;
    } else {
        _driverClass = "C_man_1";
    };
};

private _spawnData = [_spawner, true, _vehClass] call FUNC(findSpawnPosServer);
if (_spawnData isEqualTo []) exitWith {
    [_spawnerId, "vehicle", 5] call FUNC(enqueueSpawnServer);
    objNull
};
_spawnData params ["_spawnPos", "_dir"];

private _veh = createVehicle [_vehClass, _spawnPos, [], 0, "NONE"];
if (isNull _veh) exitWith {objNull};

_veh setDir _dir;
_veh setPosATL _spawnPos;
_veh enableDynamicSimulation true;

if (_customization isEqualType [] && {count _customization >= 2}) then {
    [_veh, _customization param [0, []], _customization param [1, []], true] call BIS_fnc_initVehicle;
};

_cargo params ["_weapons", "_magazines", "_items", "_backpacks"];
private _hasCustomCargo = (_weapons select 0) isNotEqualTo []
    || {(_magazines select 0) isNotEqualTo []}
    || {(_items select 0) isNotEqualTo []}
    || {(_backpacks select 0) isNotEqualTo []};

if (_hasCustomCargo) then {
    clearWeaponCargoGlobal _veh;
    clearMagazineCargoGlobal _veh;
    clearItemCargoGlobal _veh;
    clearBackpackCargoGlobal _veh;

    {
        _veh addWeaponCargoGlobal [_x, (_weapons select 1) select _forEachIndex];
    } forEach (_weapons select 0);
    {
        _veh addMagazineCargoGlobal [_x, (_magazines select 1) select _forEachIndex];
    } forEach (_magazines select 0);
    {
        _veh addItemCargoGlobal [_x, (_items select 1) select _forEachIndex];
    } forEach (_items select 0);
    {
        _veh addBackpackCargoGlobal [_x, (_backpacks select 1) select _forEachIndex];
    } forEach (_backpacks select 0);
};

private _group = createGroup [civilian, true];
if (isNull _group) exitWith {
    deleteVehicle _veh;
    diag_log "[kolmip] Civilian spawner failed to create vehicle driver group (group limit reached).";
    objNull
};

private _driver = _group createUnit [_driverClass, _spawnPos, [], 0, "NONE"];
if (isNull _driver) exitWith {
    deleteVehicle _veh;
    deleteGroup _group;
    objNull
};

if (_driverTemplates isNotEqualTo [] && {_driverLoadout isNotEqualTo _driverDefaultLoadout}) then {
    _driver setUnitLoadout [_driverLoadout, false];
};

_driver assignAsDriver _veh;
_driver moveInDriver _veh;
_group addVehicle _veh;
_group enableDynamicSimulation true;
_group setSpeedMode "LIMITED";
_group setVariable [QGVAR(spawnerId), _spawnerId];

private _entry = [_spawnerId, false, _veh, _driver];
_veh setVariable [QGVAR(spawnEntry), _entry];
_driver setVariable [QGVAR(spawnEntry), _entry];
_activeVehicles pushBack _entry;

_veh addEventHandler ["Killed", {
    params ["_killedVeh"];
    [_killedVeh, "vehicle"] call FUNC(onEntityKilledServer);
}];
_driver addEventHandler ["Killed", {
    params ["_killedDriver"];
    [_killedDriver, "vehicle"] call FUNC(onEntityKilledServer);
}];

[_group, _spawnerId] call FUNC(assignRouteServer);
_veh
