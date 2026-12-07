#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Spawns a single foot civilian from the spawner's templates and assigns an infinite loop route.
 *
 * Arguments:
 * 0: Spawner ID <STRING>
 *
 * Return Value:
 * Spawned unit, or objNull if skipped/failed <OBJECT>
 *
 * Public: No
 */

params [["_spawnerId", "", [""]]];
if (!isServer || {_spawnerId isEqualTo ""} || {isNil QGVAR(spawners)}) exitWith {objNull};

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner == 0 || {!(_spawner getOrDefault ["isActive", false])}) exitWith {objNull};

private _activeUnits = _spawner get "activeUnits";
private _limit = _spawner getOrDefault ["civilianCount", 0];
if (count _activeUnits >= _limit) exitWith {objNull};

private _templates = _spawner getOrDefault ["unitTemplates", []];
if (_templates isEqualTo []) exitWith {objNull};

private _template = selectRandom _templates;
_template params ["_className", "_loadout", "_defaultLoadout"];

private _spawnData = [_spawner, false, _className] call FUNC(findSpawnPosServer);
if (_spawnData isEqualTo []) exitWith {
    [_spawnerId, "unit", 5] call FUNC(enqueueSpawnServer);
    objNull
};
_spawnData params ["_spawnPos", "_dir"];

private _group = createGroup [civilian, true];
if (isNull _group) exitWith {
    diag_log "[kolmip] Civilian spawner failed to create civilian group (group limit reached).";
    objNull
};

private _unit = _group createUnit [_className, _spawnPos, [], 0, "NONE"];
if (isNull _unit) exitWith {
    deleteGroup _group;
    objNull
};

_unit setDir _dir;
if (_loadout isNotEqualTo _defaultLoadout) then {
    _unit setUnitLoadout [_loadout, false];
};

_group enableDynamicSimulation true;
_group setSpeedMode "LIMITED";
_group setVariable [QGVAR(spawnerId), _spawnerId];

private _entry = [_spawnerId, false, objNull, _unit];
_unit setVariable [QGVAR(spawnEntry), _entry];
_activeUnits pushBack _entry;

_unit addEventHandler ["Killed", {
    params ["_killedUnit"];
    [_killedUnit, "unit"] call FUNC(onEntityKilledServer);
}];

[_group, _spawnerId] call FUNC(assignRouteServer);
_unit
