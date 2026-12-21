#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

[QGVAR(soundEffects), "CHECKBOX", [LLSTRING(Setting_SoundEffects), LLSTRING(Setting_SoundEffects_Tooltip)], [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)], true, 0] call CBA_fnc_addSetting;

[
    QGVAR(sharePoliceIncidents),
    "CHECKBOX",
    [LLSTRING(Setting_SharePoliceIncidents), LLSTRING(Setting_SharePoliceIncidents_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    2,
    {
        if (isServer) then {
            private _settingWasInitialized = missionNamespace getVariable [QGVAR(dispatchSettingInitialized), false];
            missionNamespace setVariable [QGVAR(dispatchSettingInitialized), true];
            if (_settingWasInitialized) then {
                {
                    if (([_x] call EFUNC(common,isPolice)) || {[_x] call EFUNC(common,isEMS)} || {[_x] call EFUNC(database,isDispatcher)}) then {
                        [_x] call FUNC(syncDispatchServer);
                    };
                } forEach allPlayers;
            };
        };
    }
] call CBA_fnc_addSetting;

[
    QGVAR(deleteRecordAfterPrison),
    "CHECKBOX",
    [LLSTRING(Setting_DeleteRecordAfterPrison), LLSTRING(Setting_DeleteRecordAfterPrison_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    false,
    2
] call CBA_fnc_addSetting;

ADDON = true;
