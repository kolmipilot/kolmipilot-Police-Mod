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

if !(missionNamespace getVariable [QGVAR(enabled), true]) exitWith {
    call FUNC(stopSchedulerServer);
};

private _debug = missionNamespace getVariable [QGVAR(debug), false];
private _maxActive = missionNamespace getVariable [QGVAR(maxActive), 2];

if ((count GVAR(activeMissions)) >= _maxActive) exitWith {
    if (_debug) then {
        [format ["Scheduler tick skipped: active limit reached (%1/%2)", count GVAR(activeMissions), _maxActive]] call FUNC(log);
    };
};

if (CBA_missionTime < GVAR(nextSpawnTime)) exitWith {};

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

private _interval = (missionNamespace getVariable [QGVAR(spawnInterval), 60]) max MIN_SPAWN_INTERVAL;
GVAR(nextSpawnTime) = CBA_missionTime + _interval + random 15;

if (_debug) then {
    [format [
        "Scheduler spawn attempt (onlinePolice=%1, freeSpawnPoints=%2, active=%3/%4, nextSpawnTime=%5)",
        count _onlinePolice,
        count _freeSpawnPoints,
        count GVAR(activeMissions),
        _maxActive,
        GVAR(nextSpawnTime)
    ]] call FUNC(log);
};

[QGVAR(spawnAttempt), [_onlinePolice, _freeSpawnPoints]] call CBA_fnc_localEvent;
