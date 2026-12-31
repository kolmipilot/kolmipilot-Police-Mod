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
    GVAR(directorSettings) = createHashMap;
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
    1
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

[
    QGVAR(autoDispatchMode),
    "LIST",
    [LLSTRING(Setting_AutoDispatchMode), LLSTRING(Setting_AutoDispatchMode_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [
        [DISPATCH_AUTO, DISPATCH_NEAREST, DISPATCH_MANUAL],
        [LLSTRING(DispatchMode_Auto), LLSTRING(DispatchMode_Nearest), LLSTRING(DispatchMode_Manual)],
        0
    ],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(excludeBusyPatrols),
    "CHECKBOX",
    [LLSTRING(Setting_ExcludeBusyPatrols), LLSTRING(Setting_ExcludeBusyPatrols_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    1
] call CBA_fnc_addSetting;

[
    QGVAR(cleanupDelay),
    "SLIDER",
    [LLSTRING(Setting_CleanupDelay), LLSTRING(Setting_CleanupDelay_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [0, 900, 120, 0],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(unclaimedTimeout),
    "SLIDER",
    [LLSTRING(Setting_UnclaimedTimeout), LLSTRING(Setting_UnclaimedTimeout_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [0, 7200, 1800, 0],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(arrivalDistance),
    "SLIDER",
    [LLSTRING(Setting_ArrivalDistance), LLSTRING(Setting_ArrivalDistance_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [20, 150, 50, 0],
    1
] call CBA_fnc_addSetting;

{
    _x params ["_scenario", "_title"];
    [
        format ["%1_enableDefault_%2", QUOTE(ADDON), _scenario],
        "CHECKBOX",
        [format [LLSTRING(Setting_EnableDefault), _title], LLSTRING(Setting_EnableDefault_Tooltip)],
        [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
        true,
        1
    ] call CBA_fnc_addSetting;
} forEach [
    ["wanted_vehicle", LLSTRING(WantedVehicle_Title)],
    ["reckless_driving", LLSTRING(RecklessDriving_Title)],
    ["drug_dealing", LLSTRING(DrugDealing_Title)],
    ["disturbance", LLSTRING(Disturbance_Title)],
    ["theft", LLSTRING(Theft_Title)],
    ["gang_shooting", LLSTRING(GangShooting_Title)]
];

ADDON = true;
