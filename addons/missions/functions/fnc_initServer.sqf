#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes server-side mission registries and starts the mission scheduler when enabled.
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
if (missionNamespace getVariable [QGVAR(initialized), false]) exitWith {};

if (isNil QGVAR(spawnPoints)) then {
    GVAR(spawnPoints) = createHashMap;
};
if (isNil QGVAR(customTemplates)) then {
    GVAR(customTemplates) = createHashMap;
};
if (isNil QGVAR(defaultMissionDefs)) then {
    GVAR(defaultMissionDefs) = createHashMap;
};
if (isNil QGVAR(activeMissions)) then {
    GVAR(activeMissions) = createHashMap;
};

if (isNil QGVAR(schedulerPFH)) then {
    GVAR(schedulerPFH) = -1;
};
if (isNil QGVAR(missionCounter)) then {
    GVAR(missionCounter) = 0;
};

[] call FUNC(getClassPoolsServer);
call FUNC(registerDefaultScenariosServer);

if (isNil QGVAR(spawnAttemptEH)) then {
    GVAR(spawnAttemptEH) = [QGVAR(spawnAttempt), {
        params ["", "_freeSpawnPoints"];
        private _selection = [_freeSpawnPoints] call FUNC(selectMissionDefServer);
        if (_selection isNotEqualTo []) then {
            _selection params ["_missionDef", "_spawnPoint"];
            [_missionDef, _spawnPoint] call FUNC(spawnMissionServer);
        };
    }] call CBA_fnc_addEventHandler;
};

// Hook for registering concrete default mission definitions
[QGVAR(registerDefaultMissions), []] call CBA_fnc_localEvent;

private _interval = (["spawnInterval", 60] call FUNC(getSettingServer)) max MIN_SPAWN_INTERVAL;
GVAR(nextSpawnTime) = CBA_missionTime + _interval;
GVAR(initialized) = true;

if (missionNamespace getVariable [QGVAR(debug), false]) then {
    [format [
        "Initialized server registries (spawnPoints=%1, customTemplates=%2, defaultMissionDefs=%3, nextSpawnTime=%4)",
        count GVAR(spawnPoints),
        count GVAR(customTemplates),
        count GVAR(defaultMissionDefs),
        GVAR(nextSpawnTime)
    ]] call FUNC(log);
};

// Runs even when generation is disabled, because existing missions still need monitoring and cleanup.
call FUNC(startSchedulerServer);
