#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Periodically checks player proximity for range-gated civilian spawners.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer || {isNil QGVAR(spawners)}) exitWith {};

private _players = call FUNC(getHumanPlayersServer);
private _hasRangeSpawners = false;

{
    private _spawnerId = _x;
    private _spawner = _y;
    if (_spawner getOrDefault ["spawnOnlyInRange", false]) then {
        _hasRangeSpawners = true;
        private _detectionArea = _spawner get "detectionArea";
        private _inRange = (_players findIf {_x inArea _detectionArea}) != -1;
        private _isActive = _spawner getOrDefault ["isActive", false];
        if (_inRange isNotEqualTo _isActive) then {
            [_spawnerId, _inRange] call FUNC(setSpawnerActiveServer);
        };
    };
} forEach GVAR(spawners);

if (!_hasRangeSpawners && {!isNil QGVAR(monitorPFH)} && {GVAR(monitorPFH) >= 0}) then {
    [GVAR(monitorPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(monitorPFH) = -1;
};
