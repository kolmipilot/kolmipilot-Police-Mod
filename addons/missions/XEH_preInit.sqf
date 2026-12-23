#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

if (isServer) then {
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
    GVAR(schedulerPFH) = -1;
    GVAR(nextSpawnTime) = 0;
    GVAR(missionCounter) = 0;
    if (isNil QGVAR(spawnPointCounter)) then {
        GVAR(spawnPointCounter) = 0;
    };
    GVAR(initialized) = false;
};

[
    QGVAR(enabled),
    "CHECKBOX",
    [LLSTRING(Setting_Enabled), LLSTRING(Setting_Enabled_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    1,
    {
        params ["_value"];
        if (isServer && {missionNamespace getVariable [QGVAR(initialized), false]}) then {
            if (_value) then {
                call FUNC(startSchedulerServer);
            } else {
                call FUNC(stopSchedulerServer);
            };
        };
    }
] call CBA_fnc_addSetting;

[
    QGVAR(maxActive),
    "SLIDER",
    [LLSTRING(Setting_MaxActive), LLSTRING(Setting_MaxActive_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [1, 10, 2, 0],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(spawnInterval),
    "SLIDER",
    [LLSTRING(Setting_SpawnInterval), LLSTRING(Setting_SpawnInterval_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [15, 600, 60, 0],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(minPlayerDistance),
    "SLIDER",
    [LLSTRING(Setting_MinPlayerDistance), LLSTRING(Setting_MinPlayerDistance_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [0, 1000, 150, 0],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(debug),
    "CHECKBOX",
    [LLSTRING(Setting_Debug), LLSTRING(Setting_Debug_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    false,
    0
] call CBA_fnc_addSetting;

ADDON = true;
