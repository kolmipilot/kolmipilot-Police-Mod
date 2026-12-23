#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Picks a random eligible spawn point matching the requested categories,
 *              road requirement, cooldown, occupancy, and minimum player distance.
 *              Returns an empty hashmap and logs in debug mode when none match.
 *
 * Arguments:
 * 0: Required location category tags <ARRAY> (Default: [])
 * 1: Require a nearby road segment <BOOL> (Default: false)
 * 2: Minimum distance from any player in meters (< 0 uses CBA setting) <NUMBER> (Default: -1)
 *
 * Return Value:
 * Selected spawn point hashmap, or empty hashmap if unavailable <HASHMAP>
 *
 * Public: No
 */

if (!isServer) exitWith { createHashMap };

params [
    ["_requiredCategories", [], [[]]],
    ["_requiresRoad", false, [true]],
    ["_minPlayerDistance", -1, [0]]
];

private _candidates = [_requiredCategories, _requiresRoad, _minPlayerDistance] call FUNC(getFreeSpawnPointsServer);
if (_candidates isEqualTo []) exitWith {
    if (missionNamespace getVariable [QGVAR(debug), false]) then {
        [format [
            "No eligible spawn point found (categories=%1, requiresRoad=%2, minPlayerDistance=%3)",
            _requiredCategories,
            _requiresRoad,
            _minPlayerDistance
        ]] call FUNC(log);
    };
    createHashMap
};

selectRandom _candidates
