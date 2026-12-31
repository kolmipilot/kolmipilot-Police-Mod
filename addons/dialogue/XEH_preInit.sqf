#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

GVAR(overheadTexts) = [];
GVAR(sessionId) = -1;
GVAR(person) = objNull;

if (isServer) then {
    GVAR(sessions) = createHashMap;
    GVAR(sessionCounter) = 0;
    GVAR(monitorHandle) = -1;
    GVAR(trust) = 50;
    call FUNC(initDialogueDataServer);
};

[
    QGVAR(showOverheadText),
    "CHECKBOX",
    [LLSTRING(Setting_ShowOverheadText), LLSTRING(Setting_ShowOverheadText_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    0
] call CBA_fnc_addSetting;

[
    QGVAR(escapeChance),
    "SLIDER",
    [LLSTRING(Setting_EscapeChance), LLSTRING(Setting_EscapeChance_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [0, 3, 1, 1],
    1
] call CBA_fnc_addSetting;

[
    QGVAR(enableTrust),
    "CHECKBOX",
    [LLSTRING(Setting_EnableTrust), LLSTRING(Setting_EnableTrust_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    1
] call CBA_fnc_addSetting;

ADDON = true;
