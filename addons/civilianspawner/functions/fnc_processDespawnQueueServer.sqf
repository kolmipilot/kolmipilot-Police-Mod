#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Removes one civilian or vehicle per tick from the despawn queue and stops the PFH when empty.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer) exitWith {};

if (isNil QGVAR(despawnQueue) || {GVAR(despawnQueue) isEqualTo []}) exitWith {
    if (!isNil QGVAR(despawnPFH) && {GVAR(despawnPFH) >= 0}) then {
        [GVAR(despawnPFH)] call CBA_fnc_removePerFrameHandler;
        GVAR(despawnPFH) = -1;
    };
};

private _next = GVAR(despawnQueue) deleteAt 0;
_next params [
    ["_spawnerId", "", [""]],
    ["_spawnType", "", [""]],
    ["_entry", [], [[]]]
];

private _spawner = GVAR(spawners) getOrDefault [_spawnerId, createHashMap];
if (count _spawner > 0 && {!(_spawner getOrDefault ["isActive", false])} && {_entry isNotEqualTo []}) then {
    _entry set [1, true];
    private _activeKey = ["activeUnits", "activeVehicles"] select (_spawnType isEqualTo "vehicle");
    private _activeList = _spawner getOrDefault [_activeKey, []];
    private _idx = _activeList find _entry;
    if (_idx >= 0) then {
        _activeList deleteAt _idx;
    };

    private _safePlayerDist = (_spawner getOrDefault ["minPlayerDist", 100]) max 50;
    private _players = call FUNC(getHumanPlayersServer);

    _entry params ["", "", ["_veh", objNull, [objNull]], ["_unit", objNull, [objNull]]];
    if (_spawnType isEqualTo "vehicle") then {
        private _vehBusy = !isNull _veh && {
            ((crew _veh) findIf {isPlayer _x}) != -1
            || {(_players findIf {(_x distance2D _veh) < _safePlayerDist}) != -1}
        };
        if (!_vehBusy) then {
            if (!isNull _unit && {!isPlayer _unit}) then {
                private _unitNearPlayer = (vehicle _unit isNotEqualTo _veh)
                    && {(_players findIf {(_x distance2D _unit) < _safePlayerDist}) != -1};
                if (!_unitNearPlayer) then {
                    deleteVehicle _unit;
                };
            };
            if (!isNull _veh && {!(_veh getVariable [QEGVAR(towing,isTowed), false])}) then {
                deleteVehicle _veh;
            };
        };
    } else {
        if (!isNull _unit && {!isPlayer _unit}) then {
            private _unitNearPlayer = (_players findIf {(_x distance2D _unit) < _safePlayerDist}) != -1;
            if (!_unitNearPlayer) then {
                deleteVehicle _unit;
            };
        };
    };
};

if (GVAR(despawnQueue) isEqualTo [] && {!isNil QGVAR(despawnPFH)} && {GVAR(despawnPFH) >= 0}) then {
    [GVAR(despawnPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(despawnPFH) = -1;
};
