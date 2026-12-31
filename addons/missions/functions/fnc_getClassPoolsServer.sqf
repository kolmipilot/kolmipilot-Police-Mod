#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes and returns the server-side default class pools for dynamic missions.
 *              Uses vanilla Arma 3 base classes as fallbacks and can be overridden or extended
 *              at runtime via GVAR(classPools).
 *
 * Arguments:
 * 0: Optional pool name ("civilians", "vehicles", "armedUnits", "props") <STRING> (Default: "")
 *
 * Return Value:
 * Requested pool array, or the full class pools hashmap when _poolName is "" <HASHMAP|ARRAY>
 *
 * Public: Yes
 */

if (!isServer) exitWith { [] };

if (isNil QGVAR(classPools)) then {
    GVAR(classPools) = createHashMapFromArray [
        ["civilians", [
            "C_man_1",
            "C_man_p_beggar_F",
            "C_Man_casual_9_F",
            "C_Man_casual_5_v2_F",
            "C_man_p_fugitive_F",
            "C_man_polo_1_F",
            "C_man_polo_2_F",
            "C_man_polo_3_F",
            "C_man_polo_4_F",
            "C_man_polo_5_F",
            "C_man_polo_6_F",
            "C_man_shorts_1_F"
        ]],
        ["vehicles", [
            "C_Hatchback_01_F",
            "C_Hatchback_01_sport_F",
            "C_SUV_01_F",
            "C_Offroad_01_F",
            "C_Van_02_transport_F"
        ]],
        ["armedUnits", [
            "O_G_Soldier_F",
            "O_G_Soldier_lite_F",
            "I_G_Soldier_F",
            "I_G_Soldier_lite_F"
        ]],
        ["props", []]
    ];
};

params [["_poolName", "", [""]]];

if (_poolName isEqualTo "") exitWith { GVAR(classPools) };

GVAR(classPools) getOrDefault [_poolName, []]
