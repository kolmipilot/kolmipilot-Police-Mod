#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Selects an enabled default mission definition (weighted random) that has
 *              at least one eligible free spawn point matching its category and road rules.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [_missionDef, _spawnPoint], or [] if no matching pair is available <ARRAY>
 *
 * Public: No
 */

if (!isServer || {isNil QGVAR(defaultMissionDefs)}) exitWith { [] };

private _eligible = [];
private _totalWeight = 0;

{
    private _def = _y;
    if !(_def getOrDefault ["enabled", true]) then { continue };

    private _enabledSetting = _def getOrDefault ["enabledSetting", ""];
    if (_enabledSetting isNotEqualTo "" && {!(missionNamespace getVariable [_enabledSetting, true])}) then {
        continue;
    };

    private _weight = (_def getOrDefault ["weight", 1]) max 0;
    if (_weight <= 0) then { continue };

    private _categories = _def getOrDefault ["categories", []];
    private _requiresRoad = _def getOrDefault ["requiresRoad", false];
    private _points = [_categories, _requiresRoad] call FUNC(getFreeSpawnPointsServer);
    if (_points isEqualTo []) then { continue };

    _eligible pushBack [_def, _points, _weight];
    _totalWeight = _totalWeight + _weight;
} forEach GVAR(defaultMissionDefs);

if (_eligible isEqualTo [] || {_totalWeight <= 0}) exitWith {
    if (missionNamespace getVariable [QGVAR(debug), false]) then {
        ["No eligible default mission definition matches available spawn points"] call FUNC(log);
    };
    []
};

private _roll = random _totalWeight;
private _acc = 0;
private _selected = _eligible select -1;

{
    _acc = _acc + (_x select 2);
    if (_roll <= _acc) then {
        _selected = _x;
        break;
    };
} forEach _eligible;

[_selected select 0, selectRandom (_selected select 1)]
