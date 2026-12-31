#include "defineRes.hpp"

class GVAR(RadialPicture) {
    deletable = 1;
    fade = 0;
    access = 0;
    type = 0;
    idc = -1;
    // Picture
    style = 48;
    x = 0;
    y = 0;
    w = 0;
    h = 0;
    colorBackground[] = {0, 0, 0, 0};
    colorText[] = {1, 1, 1, 1};
    font = "RobotoCondensed";
    sizeEx = 0;
    lineSpacing = 0;
    shadow = 0;
    text = "";
};

class GVAR(RadialLabel) {
    deletable = 1;
    fade = 0;
    access = 0;
    type = 13;
    idc = -1;
    style = 0;
    x = 0;
    y = 0;
    w = 0;
    h = 0;
    colorText[] = {1, 1, 1, 1};
    size = QUOTE(0.019 * safeZoneH);
    shadow = 1;
    text = "";
    class Attributes {
        font = "RobotoCondensed";
        color = "#ffffff";
        align = "center";
        shadow = 1;
    };
};

class GVAR(radialMenu) {
    idd = IDD_RADIAL_MENU;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = QUOTE(call FUNC(onRadialMenuLoad));
    onMouseMoving = QUOTE([_this select 0] call FUNC(updateRadialSelection));
    onMouseButtonDown = QUOTE(call FUNC(onRadialMenuClick));

    class controlsBackground {
        class Wheel: GVAR(RadialPicture) {
            x = QUOTE(safeZoneX + (safeZoneW - RADIAL_SIZE_W) / 2);
            y = QUOTE(safeZoneY + (safeZoneH - RADIAL_SIZE_H) / 2);
            w = QUOTE(RADIAL_SIZE_W);
            h = QUOTE(RADIAL_SIZE_H);
            text = QPATHTOF(data\wheel_ca.paa);
        };
        class Highlight: Wheel {
            idc = IDC_RADIAL_HIGHLIGHT;
            text = "";
        };
    };

    class controls {
        // Light behind the picture, because many weapons are black
        class Glow: GVAR(RadialPicture) {
            idc = IDC_RADIAL_GLOW;
            x = QUOTE(safeZoneX + safeZoneW / 2 - 0.20 * RADIAL_SIZE_W);
            y = QUOTE(safeZoneY + safeZoneH / 2 - 0.19 * RADIAL_SIZE_H);
            w = QUOTE(0.40 * RADIAL_SIZE_W);
            h = QUOTE(0.22 * RADIAL_SIZE_H);
        };
        class WeaponPicture: GVAR(RadialPicture) {
            idc = IDC_RADIAL_PICTURE;
            // Picture that keeps its proportions
            style = 2096;
            x = QUOTE(safeZoneX + safeZoneW / 2 - 0.15 * RADIAL_SIZE_W);
            y = QUOTE(safeZoneY + safeZoneH / 2 - 0.155 * RADIAL_SIZE_H);
            w = QUOTE(0.30 * RADIAL_SIZE_W);
            h = QUOTE(0.15 * RADIAL_SIZE_H);
        };
        class WeaponText: GVAR(RadialLabel) {
            idc = IDC_RADIAL_TEXT;
            x = QUOTE(safeZoneX + safeZoneW / 2 - 0.20 * RADIAL_SIZE_W);
            y = QUOTE(safeZoneY + safeZoneH / 2);
            w = QUOTE(0.40 * RADIAL_SIZE_W);
            h = QUOTE(0.16 * RADIAL_SIZE_H);
            size = QUOTE(0.022 * safeZoneH);
        };
    };
};
