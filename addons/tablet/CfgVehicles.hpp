class CfgFactionClasses {
    class kolmip {
        displayName = CSTRING(Modules_Category);
        side = 7;
        priority = 2;
    };
};

class CfgVehicles {
    class Item_Base_F;
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
        };
        class ModuleDescription;
    };

    class GVAR(policeTabletItem): Item_Base_F {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(PoliceTablet_DisplayName);
        author = AUTHOR;
        vehicleClass = "Items";
        editorCategory = "EdCat_Equipment";
        editorSubcategory = "EdSubcat_InventoryItems";
        class TransportItems {
            class GVAR(policeTablet) {
                name = QGVAR(policeTablet);
                count = 1;
            };
        };
    };

    class GVAR(moduleRegisterVehicle): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_RegisterVehicle);
        category = "kolmip";
        function = QFUNC(moduleRegisterVehicle);
        isGlobal = 1;
        isTriggerActivated = 1;
        class Arguments {
            class Plate {
                displayName = CSTRING(Module_VehiclePlate);
                description = CSTRING(Module_VehiclePlate_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class OwnerId {
                displayName = CSTRING(Module_VehicleOwner);
                description = CSTRING(Module_VehicleOwner_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class VehicleType {
                displayName = CSTRING(Module_VehicleType);
                description = CSTRING(Module_VehicleType_Description);
                typeName = "NUMBER";
                defaultValue = 0;
                class values {
                    class Civilian {
                        name = CSTRING(VehicleType_Civilian);
                        value = 0;
                    };
                    class Police {
                        name = CSTRING(VehicleType_Police);
                        value = 1;
                    };
                    class EMS {
                        name = CSTRING(VehicleType_EMS);
                        value = 2;
                    };
                };
            };
            class IsWanted {
                displayName = CSTRING(Module_VehicleWanted);
                description = CSTRING(Module_VehicleWanted_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class WantedReason {
                displayName = CSTRING(Module_VehicleWantedReason);
                typeName = "STRING";
                defaultValue = "";
            };
            class Notes {
                displayName = CSTRING(Module_VehicleNotes);
                typeName = "STRING";
                defaultValue = "";
            };
        };
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_RegisterVehicle_Description);
            sync[] = {"AnyVehicle", "AnyPerson"};
        };
    };

    class GVAR(moduleConfigurePerson): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_ConfigurePerson);
        category = "kolmip";
        function = QFUNC(moduleConfigurePerson);
        isGlobal = 1;
        isTriggerActivated = 1;
        class Arguments {
            class IsDispatcher {
                displayName = CSTRING(Module_IsDispatcher);
                description = CSTRING(Module_IsDispatcher_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class IsEMS {
                displayName = CSTRING(Eden_IsEMS_DisplayName);
                description = CSTRING(Eden_IsEMS_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Status {
                displayName = CSTRING(Eden_PersonStatus_DisplayName);
                typeName = "NUMBER";
                defaultValue = 0;
                class values {
                    class NotConfigured {
                        name = CSTRING(Eden_PersonStatus_NotConfigured);
                        value = 0;
                    };
                    class Innocent {
                        name = CSTRING(Eden_PersonStatus_Innocent);
                        value = 1;
                    };
                    class Wanted {
                        name = CSTRING(Eden_PersonStatus_Wanted);
                        value = 2;
                    };
                    class Police {
                        name = CSTRING(Eden_PersonStatus_Police);
                        value = 3;
                    };
                    class EMS {
                        name = CSTRING(Eden_PersonStatus_EMS);
                        value = 4;
                    };
                };
            };
            class DangerLevel {
                displayName = CSTRING(Eden_DangerLevel_DisplayName);
                description = CSTRING(Eden_DangerLevel_Description);
                typeName = "NUMBER";
                defaultValue = -1;
                class values {
                    class Automatic {
                        name = CSTRING(Eden_DangerLevel_Automatic);
                        value = -1;
                    };
                    class Level0 {
                        name = "0";
                        value = 0;
                    };
                    class Level1 {
                        name = "1";
                        value = 1;
                    };
                    class Level2 {
                        name = "2";
                        value = 2;
                    };
                    class Level3 {
                        name = "3";
                        value = 3;
                    };
                    class Level4 {
                        name = "4";
                        value = 4;
                    };
                    class Level5 {
                        name = "5";
                        value = 5;
                    };
                    class Level6 {
                        name = "6";
                        value = 6;
                    };
                    class Level7 {
                        name = "7";
                        value = 7;
                    };
                    class Level8 {
                        name = "8";
                        value = 8;
                    };
                    class Level9 {
                        name = "9";
                        value = 9;
                    };
                    class Level10 {
                        name = "10";
                        value = 10;
                    };
                };
            };
            class WantedReason {
                displayName = CSTRING(Eden_WantedReason_DisplayName);
                description = CSTRING(Eden_WantedReason_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class RegisterVehicle {
                displayName = CSTRING(Module_RegisterVehicle_Option);
                description = CSTRING(Module_RegisterVehicle_Option_Description);
                typeName = "BOOL";
                defaultValue = 1;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_ConfigurePerson_Description);
            sync[] = {"AnyPerson", "AnyVehicle"};
        };
    };

    class GVAR(moduleZeusConfigurePerson): Module_F {
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(Zeus_RegisterPersonModule);
        category = "kolmip";
        function = QFUNC(moduleZeusConfigurePerson);
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 1;
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Zeus_RegisterPersonModule_Description);
            sync[] = {};
        };
    };

    class GVAR(moduleZeusRegisterVehicle): Module_F {
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(Zeus_RegisterVehicleModule);
        category = "kolmip";
        function = QFUNC(moduleZeusRegisterVehicle);
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 1;
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Zeus_RegisterVehicleModule_Description);
            sync[] = {};
        };
    };

    class GVAR(moduleCreateDispatchIncident): Module_F {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Module_CreateDispatchIncident);
        category = "kolmip";
        function = QFUNC(moduleCreateDispatchIncident);
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 1;
        class Attributes: AttributesBase {
            class Title: Edit {
                property = "kolmip_tablet_moduleCreateDispatchIncident_Title";
                displayName = CSTRING(Module_IncidentTitle);
                tooltip = CSTRING(Module_IncidentTitle_Description);
                control = "EditShort";
            };
            class Description: Edit {
                property = "kolmip_tablet_moduleCreateDispatchIncident_Description";
                displayName = CSTRING(Module_IncidentDescription);
                tooltip = CSTRING(Module_IncidentDescription_Description);
                control = "EditMulti5";
            };
            class ModuleDescription: ModuleDescription {};
        };
        class Arguments {
            class Title {
                displayName = CSTRING(Module_IncidentTitle);
                description = CSTRING(Module_IncidentTitle_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class Description {
                displayName = CSTRING(Module_IncidentDescription);
                description = CSTRING(Module_IncidentDescription_Description);
                typeName = "STRING";
                defaultValue = "";
            };
        };
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_CreateDispatchIncident_Description);
            sync[] = {"EmptyDetector"};
        };
    };

    class GVAR(modulePrisonArea): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_PrisonArea);
        category = "kolmip";
        function = QFUNC(modulePrisonArea);
        isGlobal = 1;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 1;
        class Arguments {
            class Width {
                displayName = CSTRING(Module_PrisonWidth);
                description = CSTRING(Module_PrisonWidth_Description);
                typeName = "NUMBER";
                defaultValue = 3;
            };
            class Depth {
                displayName = CSTRING(Module_PrisonDepth);
                description = CSTRING(Module_PrisonDepth_Description);
                typeName = "NUMBER";
                defaultValue = 3;
            };
            class Height {
                displayName = CSTRING(Module_PrisonHeight);
                description = CSTRING(Module_PrisonHeight_Description);
                typeName = "NUMBER";
                defaultValue = 2;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_PrisonArea_Description);
            sync[] = {};
        };
    };
};
