#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Periodic server-side tick checking active mission limit, spawn cooldown,
 *              online police availability, free spawn points, and registered mission definitions.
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

if !(["enabled", true] call FUNC(getSettingServer)) exitWith {};
if (CBA_missionTime < GVAR(nextSpawnTime)) exitWith {};

private _debug = missionNamespace getVariable [QGVAR(debug), false];
private _maxActive = ["maxActive", 2] call FUNC(getSettingServer);
private _interval = (["spawnInterval", 60] call FUNC(getSettingServer)) max MIN_SPAWN_INTERVAL;
GVAR(nextSpawnTime) = CBA_missionTime + _interval + random 15;

// Finished missions that wait for cleanup do not block new ones.
private _activeCount = { (_x get "state") isEqualTo "active" } count values GVAR(activeMissions);

if (_activeCount >= _maxActive) exitWith {
    if (_debug) then {
        [format ["Scheduler tick skipped: active limit reached (%1/%2)", _activeCount, _maxActive]] call FUNC(log);
    };
};

private _onlinePolice = call FUNC(getOnlinePoliceServer);
if (_onlinePolice isEqualTo []) exitWith {
    if (_debug) then {
        ["Scheduler tick skipped: no online police players available"] call FUNC(log);
    };
};

private _freeSpawnPoints = [] call FUNC(getFreeSpawnPointsServer);
if (_freeSpawnPoints isEqualTo []) exitWith {
    if (_debug) then {
        ["Scheduler tick skipped: no free spawn points available"] call FUNC(log);
    };
};

if ((count GVAR(defaultMissionDefs)) isEqualTo 0 && {(count GVAR(customTemplates)) isEqualTo 0}) exitWith {
    if (_debug) then {
        ["Scheduler tick skipped: no default mission definitions or custom templates registered"] call FUNC(log);
    };
};

if (_debug) then {
    [format [
        "Scheduler spawn attempt (onlinePolice=%1, freeSpawnPoints=%2, active=%3/%4, nextSpawnTime=%5)",
        count _onlinePolice,
        count _freeSpawnPoints,
        _activeCount,
        _maxActive,
        GVAR(nextSpawnTime)
    ]] call FUNC(log);
};

[QGVAR(spawnAttempt), [_onlinePolice, _freeSpawnPoints]] call CBA_fnc_localEvent;
