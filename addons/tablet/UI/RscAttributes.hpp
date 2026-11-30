class GVAR(zeusIncidentDialog) {
    idd = IDD_ZEUS_INCIDENT;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {
        class Background: GVAR(RscText) {
            x = QUOTE(safezoneX + (safezoneW - 0.42 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2);
            w = QUOTE(0.42 * safezoneW);
            h = QUOTE(0.36 * safezoneH);
            colorBackground[] = {0.04, 0.06, 0.09, 0.98};
        };
    };

    class controls {
        class Header: GVAR(RscText) {
            x = QUOTE(safezoneX + (safezoneW - 0.42 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2);
            w = QUOTE(0.42 * safezoneW);
            h = QUOTE(0.045 * safezoneH);
            text = CSTRING(Dispatch_CreateTitle);
            colorBackground[] = {0.12, 0.27, 0.45, 1};
            font = "RobotoCondensedBold";
        };
        class TitleLabel: GVAR(RscText) {
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.060 * safezoneH);
            w = QUOTE(0.39 * safezoneW);
            text = CSTRING(Dispatch_Title);
        };
        class TitleInput: GVAR(RscEdit) {
            idc = IDC_ZEUS_INCIDENT_TITLE;
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.085 * safezoneH);
            w = QUOTE(0.39 * safezoneW);
            h = QUOTE(0.035 * safezoneH);
        };
        class DescriptionLabel: GVAR(RscText) {
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.132 * safezoneH);
            w = QUOTE(0.39 * safezoneW);
            text = CSTRING(Dispatch_Description);
        };
        class DescriptionInput: GVAR(RscEditMulti) {
            idc = IDC_ZEUS_INCIDENT_DESCRIPTION;
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.157 * safezoneH);
            w = QUOTE(0.39 * safezoneW);
            h = QUOTE(0.11 * safezoneH);
        };
        class Submit: GVAR(RscButton) {
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.285 * safezoneH);
            w = QUOTE(0.18 * safezoneW);
            text = CSTRING(Dispatch_Create);
            colorBackground[] = {0.12, 0.38, 0.24, 1};
            onButtonClick = QUOTE(call FUNC(submitZeusIncidentDialog));
        };
        class Cancel: GVAR(RscButton) {
            x = QUOTE(safezoneX + (safezoneW - 0.39 * safezoneW) / 2 + 0.21 * safezoneW);
            y = QUOTE(safezoneY + (safezoneH - 0.36 * safezoneH) / 2 + 0.285 * safezoneH);
            w = QUOTE(0.18 * safezoneW);
            text = CSTRING(Btn_Cancel);
            colorBackground[] = {0.20, 0.24, 0.30, 1};
            onButtonClick = QUOTE(closeDialog 0);
        };
    };
};

class GVAR(zeusRegisterPersonDialog) {
    idd = IDD_ZEUS_REGISTER_PERSON;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {
        class Background: GVAR(RscText) {
            x = QUOTE(safezoneX + safezoneW * 0.27); y = QUOTE(safezoneY + safezoneH * 0.19);
            w = QUOTE(safezoneW * 0.46); h = QUOTE(safezoneH * 0.62);
            colorBackground[] = {0.04, 0.06, 0.09, 0.98};
        };
        class Header: GVAR(RscText) {
            x = QUOTE(safezoneX + safezoneW * 0.27); y = QUOTE(safezoneY + safezoneH * 0.19);
            w = QUOTE(safezoneW * 0.46); h = QUOTE(safezoneH * 0.045);
            text = CSTRING(Zeus_PersonDialogTitle); colorBackground[] = {0.12, 0.27, 0.45, 1}; font = "RobotoCondensedBold";
        };
    };
    class controls {
        class TargetLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.25); w = QUOTE(safezoneW * 0.42); text = CSTRING(Zeus_SelectPerson); };
        class Target: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_TARGET; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.278); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.035); };
        class StatusLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.325); w = QUOTE(safezoneW * 0.20); text = CSTRING(Eden_PersonStatus_DisplayName); };
        class Status: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_STATUS; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.35); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class DangerLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.325); w = QUOTE(safezoneW * 0.20); text = CSTRING(Eden_DangerLevel_DisplayName); };
        class Danger: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_DANGER; x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.35); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class DispatcherLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.405); w = QUOTE(safezoneW * 0.20); text = CSTRING(Module_IsDispatcher); };
        class Dispatcher: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_DISPATCHER; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.43); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class EMSLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.405); w = QUOTE(safezoneW * 0.20); text = CSTRING(Eden_IsEMS_DisplayName); };
        class EMS: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_EMS; x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.43); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class RegisterVehicleLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.485); w = QUOTE(safezoneW * 0.42); text = CSTRING(Module_RegisterVehicle_Option); };
        class RegisterVehicle: GVAR(RscCombo) { idc = IDC_ZEUS_PERSON_REGISTER_VEHICLE; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.51); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.035); };
        class WantedReasonLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.565); w = QUOTE(safezoneW * 0.42); text = CSTRING(Eden_WantedReason_DisplayName); };
        class WantedReason: GVAR(RscEdit) { idc = IDC_ZEUS_PERSON_WANTED_REASON; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.59); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.035); };
        class Submit: GVAR(RscButton) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.70); w = QUOTE(safezoneW * 0.20); text = CSTRING(Zeus_SaveRegistration); onButtonClick = QUOTE(call FUNC(submitZeusPersonDialog)); };
        class Cancel: GVAR(RscButton) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.70); w = QUOTE(safezoneW * 0.20); text = CSTRING(Btn_Cancel); onButtonClick = QUOTE(closeDialog 0); };
    };
};

class GVAR(zeusRegisterVehicleDialog) {
    idd = IDD_ZEUS_REGISTER_VEHICLE;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {
        class Background: GVAR(RscText) {
            x = QUOTE(safezoneX + safezoneW * 0.27); y = QUOTE(safezoneY + safezoneH * 0.15);
            w = QUOTE(safezoneW * 0.46); h = QUOTE(safezoneH * 0.70);
            colorBackground[] = {0.04, 0.06, 0.09, 0.98};
        };
        class Header: GVAR(RscText) {
            x = QUOTE(safezoneX + safezoneW * 0.27); y = QUOTE(safezoneY + safezoneH * 0.15);
            w = QUOTE(safezoneW * 0.46); h = QUOTE(safezoneH * 0.045);
            text = CSTRING(Zeus_VehicleDialogTitle); colorBackground[] = {0.12, 0.27, 0.45, 1}; font = "RobotoCondensedBold";
        };
    };
    class controls {
        class VehicleLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.21); w = QUOTE(safezoneW * 0.42); text = CSTRING(Zeus_SelectVehicle); };
        class Vehicle: GVAR(RscCombo) { idc = IDC_ZEUS_VEHICLE_TARGET; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.238); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.035); onLBSelChanged = QUOTE(call FUNC(updateZeusVehicleOwners)); };
        class OwnerLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.285); w = QUOTE(safezoneW * 0.42); text = CSTRING(Zeus_SelectVehicleOwner); };
        class Owner: GVAR(RscCombo) { idc = IDC_ZEUS_VEHICLE_OWNER; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.313); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.035); };
        class PlateLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.36); w = QUOTE(safezoneW * 0.20); text = CSTRING(Module_VehiclePlate); };
        class Plate: GVAR(RscEdit) { idc = IDC_ZEUS_VEHICLE_PLATE; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.385); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class TypeLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.36); w = QUOTE(safezoneW * 0.20); text = CSTRING(Module_VehicleType); };
        class Type: GVAR(RscCombo) { idc = IDC_ZEUS_VEHICLE_TYPE; x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.385); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class WantedLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.43); w = QUOTE(safezoneW * 0.20); text = CSTRING(Module_VehicleWanted); };
        class Wanted: GVAR(RscCombo) { idc = IDC_ZEUS_VEHICLE_WANTED; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.455); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class ReasonLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.43); w = QUOTE(safezoneW * 0.20); text = CSTRING(Module_VehicleWantedReason); };
        class Reason: GVAR(RscEdit) { idc = IDC_ZEUS_VEHICLE_REASON; x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.455); w = QUOTE(safezoneW * 0.20); h = QUOTE(safezoneH * 0.035); };
        class NotesLabel: GVAR(RscText) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.50); w = QUOTE(safezoneW * 0.42); text = CSTRING(Module_VehicleNotes); };
        class Notes: GVAR(RscEditMulti) { idc = IDC_ZEUS_VEHICLE_NOTES; x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.525); w = QUOTE(safezoneW * 0.42); h = QUOTE(safezoneH * 0.15); };
        class Submit: GVAR(RscButton) { x = QUOTE(safezoneX + safezoneW * 0.29); y = QUOTE(safezoneY + safezoneH * 0.72); w = QUOTE(safezoneW * 0.20); text = CSTRING(Zeus_SaveRegistration); onButtonClick = QUOTE(call FUNC(submitZeusVehicleDialog)); };
        class Cancel: GVAR(RscButton) { x = QUOTE(safezoneX + safezoneW * 0.51); y = QUOTE(safezoneY + safezoneH * 0.72); w = QUOTE(safezoneW * 0.20); text = CSTRING(Btn_Cancel); onButtonClick = QUOTE(closeDialog 0); };
    };
};
