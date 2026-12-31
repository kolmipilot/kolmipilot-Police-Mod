class RscText;
class RscButton;
class RscStructuredText;
class RscControlsGroupNoHScrollbars;

#define CHOICE(INDEX) \
    class Choice##INDEX: GVAR(ChoiceButton) { \
        idc = IDC_DIALOGUE_CHOICE + INDEX; \
        y = QUOTE(safezoneY + (0.625 + INDEX * 0.026) * safezoneH); \
    }

class GVAR(ChoiceButton): RscButton {
    idc = -1;
    // Left aligned text
    style = 0;
    x = QUOTE(safezoneX + 0.525 * safezoneW);
    y = 0;
    w = QUOTE(0.225 * safezoneW);
    h = QUOTE(0.024 * safezoneH);
    text = "";
    font = "RobotoCondensed";
    sizeEx = QUOTE(0.018 * safezoneH);
    colorBackground[] = {0.10, 0.18, 0.28, 1};
    colorBackgroundActive[] = {0.15, 0.35, 0.60, 1};
    colorFocused[] = {0.10, 0.18, 0.28, 1};
    colorDisabled[] = {0.6, 0.6, 0.6, 1};
    colorBackgroundDisabled[] = {0.08, 0.12, 0.18, 1};
    onButtonClick = QUOTE(call FUNC(onChoiceClick));
};

class GVAR(dialog) {
    idd = IDD_DIALOGUE;
    movingEnable = 1;
    enableSimulation = 1;
    onLoad = QUOTE(call FUNC(onDialogLoad));
    onUnload = QUOTE(call FUNC(onDialogUnload));

    class ControlsBackground {
        class Background: RscText {
            idc = -1;
            x = QUOTE(safezoneX + 0.24 * safezoneW);
            y = QUOTE(safezoneY + 0.585 * safezoneH);
            w = QUOTE(0.52 * safezoneW);
            h = QUOTE(0.365 * safezoneH);
            colorBackground[] = {0.05, 0.08, 0.12, 0.88};
        };
        class Header: RscText {
            idc = IDC_DIALOGUE_NAME;
            x = QUOTE(safezoneX + 0.24 * safezoneW);
            y = QUOTE(safezoneY + 0.585 * safezoneH);
            w = QUOTE(0.285 * safezoneW);
            h = QUOTE(0.032 * safezoneH);
            font = "RobotoCondensedBold";
            sizeEx = QUOTE(0.022 * safezoneH);
            colorBackground[] = {0.12, 0.26, 0.44, 1};
            text = "";
        };
        class Status: RscText {
            idc = IDC_DIALOGUE_STATUS;
            // Right aligned text
            style = 1;
            x = QUOTE(safezoneX + 0.525 * safezoneW);
            y = QUOTE(safezoneY + 0.585 * safezoneH);
            w = QUOTE(0.235 * safezoneW);
            h = QUOTE(0.032 * safezoneH);
            sizeEx = QUOTE(0.018 * safezoneH);
            colorBackground[] = {0.12, 0.26, 0.44, 1};
            text = "";
        };
    };

    class Controls {
        class HistoryGroup: RscControlsGroupNoHScrollbars {
            idc = IDC_DIALOGUE_HISTORY_GROUP;
            x = QUOTE(safezoneX + 0.248 * safezoneW);
            y = QUOTE(safezoneY + 0.625 * safezoneH);
            w = QUOTE(0.27 * safezoneW);
            h = QUOTE(0.312 * safezoneH);
            class Controls {
                class History: RscStructuredText {
                    idc = IDC_DIALOGUE_HISTORY;
                    x = 0;
                    y = 0;
                    w = QUOTE(0.258 * safezoneW);
                    h = QUOTE(0.312 * safezoneH);
                    size = QUOTE(0.020 * safezoneH);
                    text = "";
                };
            };
        };
        CHOICE(0);
        CHOICE(1);
        CHOICE(2);
        CHOICE(3);
        CHOICE(4);
        CHOICE(5);
        CHOICE(6);
        CHOICE(7);
        CHOICE(8);
        CHOICE(9);
        CHOICE(10);
        CHOICE(11);
    };
};
