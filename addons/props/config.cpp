#include "script_component.hpp"

#define ITEM_LIST \
    QGVAR(roll_1), QGVAR(roll_3), QGVAR(roll_6), \
    QGVAR(bag_powder), QGVAR(bag_weed), QGVAR(brick_1), QGVAR(brick_3)

#define GROUND_LIST \
    QGVAR(item_roll_1), QGVAR(item_roll_3), QGVAR(item_roll_6), \
    QGVAR(item_bag_powder), QGVAR(item_bag_weed), QGVAR(item_brick_1), QGVAR(item_brick_3)

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        author = AUTHOR;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"kolmip_main", "cba_common", "A3_Weapons_F"};
        units[] = {GROUND_LIST};
        weapons[] = {ITEM_LIST};
    };
};

#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"
