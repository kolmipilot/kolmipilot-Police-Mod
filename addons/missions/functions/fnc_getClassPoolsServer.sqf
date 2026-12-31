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
        ["fastVehicles", [
            "C_Hatchback_01_sport_F",
            "C_SUV_01_F",
            // Used only when the Ivory car mod is loaded.
            "ivory_supra",
            "ivory_rs4",
            "ivory_e36",
            "ivory_m3",
            "ivory_challenger",
            "ivory_charger",
            "ivory_lfa",
            "ivory_evox",
            "ivory_r34",
            "ivory_wrx"
        ]],
        ["drugs", [
            ["kolmip_props_bag_weed", 4],
            ["kolmip_props_bag_powder", 3],
            ["kolmip_props_roll_1", 3],
            ["kolmip_props_roll_3", 1],
            ["kolmip_props_roll_6", 1],
            ["kolmip_props_brick_1", 1],
            ["kolmip_props_brick_3", 1]
        ]],
        ["loot", ["ItemWatch", "ItemGPS", "ItemRadio", "Binocular", "Rangefinder"]]
    ];
};

params [["_poolName", "", [""]]];

if (_poolName isEqualTo "") exitWith { GVAR(classPools) };

GVAR(classPools) getOrDefault [_poolName, []]
