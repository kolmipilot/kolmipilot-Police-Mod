#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

if (isServer && {isNil QGVAR(impounds)}) then {
    GVAR(impounds) = [];
};

// Reason ID and text. The ID travels over the network, the text stays local.
GVAR(reasons) = [
    ["parking", LSTRING(Reason_Parking)],
    ["abandoned", LSTRING(Reason_Abandoned)],
    ["damaged", LSTRING(Reason_Damaged)],
    ["evidence", LSTRING(Reason_Evidence)],
    ["arrest", LSTRING(Reason_Arrest)],
    ["documents", LSTRING(Reason_Documents)]
];

[
    QGVAR(enabled),
    "CHECKBOX",
    [LLSTRING(Setting_Enabled), LLSTRING(Setting_Enabled_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    true,
    1
] call CBA_fnc_addSetting;

[
    QGVAR(delay),
    "SLIDER",
    [LLSTRING(Setting_Delay), LLSTRING(Setting_Delay_Tooltip)],
    [QUOTE(MOD_NAME), QUOTE(COMPONENT_BEAUTIFIED)],
    [0, 300, 30, 0],
    1
] call CBA_fnc_addSetting;

ADDON = true;
