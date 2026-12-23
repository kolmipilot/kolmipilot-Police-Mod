#define ITEM(var,ground,title) \
    class GVAR(ground): Item_Base_F { \
        scope = 2; \
        scopeCurator = 2; \
        author = AUTHOR; \
        displayName = title; \
        editorCategory = "EdCat_Equipment"; \
        editorSubcategory = "EdSubcat_InventoryItems"; \
        vehicleClass = "Items"; \
        class TransportItems { \
            class GVAR(var) { \
                name = QGVAR(var); \
                count = 1; \
            }; \
        }; \
    }

class CfgVehicles {
    class Item_Base_F;

    ITEM(roll_1,item_roll_1,CSTRING(Display_Roll1));
    ITEM(roll_3,item_roll_3,CSTRING(Display_Roll3));
    ITEM(roll_6,item_roll_6,CSTRING(Display_Roll6));
    ITEM(bag_powder,item_bag_powder,CSTRING(Display_BagPowder));
    ITEM(bag_weed,item_bag_weed,CSTRING(Display_BagWeed));
    ITEM(brick_1,item_brick_1,CSTRING(Display_Brick1));
    ITEM(brick_3,item_brick_3,CSTRING(Display_Brick3));
};

#undef ITEM
