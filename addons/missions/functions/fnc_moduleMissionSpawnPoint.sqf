#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers an Eden mission spawn point module on the server with its
 *              location categories, azimuth, road check, jitter radius, cooldown, and district name.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized objects <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_synchronizedObjects", [], [[]]],
    ["_activated", false, [true]]
];

if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

if (isNil QGVAR(spawnPoints)) then {
    GVAR(spawnPoints) = createHashMap;
};
if (isNil QGVAR(spawnPointCounter)) then {
    GVAR(spawnPointCounter) = 0;
};

private _toBool = {
    params ["_val"];
    if (_val isEqualType true) exitWith { _val };
    if (_val isEqualType 0) exitWith { _val > 0 };
    false
};

private _spawnPointId = _logic getVariable [QGVAR(spawnPointId), ""];
if (_spawnPointId isEqualTo "") then {
    GVAR(spawnPointCounter) = GVAR(spawnPointCounter) + 1;
    _spawnPointId = format ["sp_%1", GVAR(spawnPointCounter)];
    _logic setVariable [QGVAR(spawnPointId), _spawnPointId];
};

private _categoryMap = [
    ["Cat_Residential", "residential"],
    ["Cat_Slums", "slums"],
    ["Cat_Luxury", "luxury"],
    ["Cat_PublicInstitution", "public_institution"],
    ["Cat_Airport", "airport"],
    ["Cat_Port", "port"],
    ["Cat_Industrial", "industrial"],
    ["Cat_Road", "road"]
];

private _categories = [];
{
    _x params ["_attr", "_tag"];
    if ([_logic getVariable [_attr, false]] call _toBool) then {
        _categories pushBackUnique _tag;
    };
} forEach _categoryMap;

private _anyLocation = [_logic getVariable ["AnyLocation", false]] call _toBool;
private _requiresRoad = [_logic getVariable ["RequiresRoad", false]] call _toBool;
private _jitterRadius = (_logic getVariable ["JitterRadius", 0]) max 0;
private _cooldown = (_logic getVariable ["Cooldown", 300]) max 0;
private _districtName = _logic getVariable ["DistrictName", ""];
if !(_districtName isEqualType "") then {
    _districtName = str _districtName;
};

private _pos = getPosATL _logic;
private _dir = getDir _logic;
private _nearbyRoads = _pos nearRoads DEFAULT_ROAD_SEARCH_RADIUS;
private _hasNearbyRoad = (_nearbyRoads isNotEqualTo []);

private _entry = createHashMapFromArray [
    ["id", _spawnPointId],
    ["pos", _pos],
    ["dir", _dir],
    ["anyLocation", _anyLocation],
    ["categories", _categories],
    ["requiresRoad", _requiresRoad],
    ["hasNearbyRoad", _hasNearbyRoad],
    ["roadRadius", DEFAULT_ROAD_SEARCH_RADIUS],
    ["jitterRadius", _jitterRadius],
    ["cooldown", _cooldown],
    ["lastUsed", -1],
    ["districtName", _districtName],
    ["occupiedBy", ""],
    ["module", _logic]
];

GVAR(spawnPoints) set [_spawnPointId, _entry];

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format [
        "Registered spawn point '%1' (pos=%2, dir=%3, any=%4, categories=%5, requiresRoad=%6, hasRoad=%7, jitter=%8, cooldown=%9, district='%10')",
        _spawnPointId,
        _pos,
        _dir,
        _anyLocation,
        _categories,
        _requiresRoad,
        _hasNearbyRoad,
        _jitterRadius,
        _cooldown,
        _districtName
    ]] call FUNC(log);

    if (!_anyLocation && {_categories isEqualTo []}) then {
        [format ["Spawn point '%1' has no categories and AnyLocation is disabled; it will not match any mission", _spawnPointId]] call FUNC(log);
    };

    if (_requiresRoad && {!_hasNearbyRoad}) then {
        [format ["Spawn point '%1' requires a road, but no road segment was found within %2m", _spawnPointId, DEFAULT_ROAD_SEARCH_RADIUS]] call FUNC(log);
    };
};
