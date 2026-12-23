#define ITEM(var,icon,title,itemMass) \
    class GVAR(var): CBA_MiscItem { \
        scope = 2; \
        scopeArsenal = 2; \
        author = AUTHOR; \
        displayName = title; \
        descriptionShort = CSTRING(Description); \
        model = QPATHTOF(data\var.p3d); \
        picture = QPATHTOF(data\icon.paa); \
        class ItemInfo: CBA_MiscItem_ItemInfo { \
            mass = itemMass; \
        }; \
    }

class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    ITEM(roll_1,icon_roll_1_ca,CSTRING(Display_Roll1),1);
    ITEM(roll_3,icon_roll_3_ca,CSTRING(Display_Roll3),3);
    ITEM(roll_6,icon_roll_6_ca,CSTRING(Display_Roll6),6);
    ITEM(bag_powder,icon_bag_powder_ca,CSTRING(Display_BagPowder),1);
    ITEM(bag_weed,icon_bag_weed_ca,CSTRING(Display_BagWeed),1);
    ITEM(brick_1,icon_brick_1_ca,CSTRING(Display_Brick1),22);
    ITEM(brick_3,icon_brick_3_ca,CSTRING(Display_Brick3),66);
};

#undef ITEM
