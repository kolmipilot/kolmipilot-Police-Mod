class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };

    class GVAR(moduleMissionSpawnPoint): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_SpawnPoint_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleMissionSpawnPoint);
        isGlobal = 0;
        isTriggerActivated = 0;

        class Arguments {
            class DistrictName {
                displayName = CSTRING(Arg_DistrictName_DisplayName);
                description = CSTRING(Arg_DistrictName_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class AnyLocation {
                displayName = CSTRING(Arg_AnyLocation_DisplayName);
                description = CSTRING(Arg_AnyLocation_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Residential {
                displayName = CSTRING(Cat_Residential);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Slums {
                displayName = CSTRING(Cat_Slums);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Luxury {
                displayName = CSTRING(Cat_Luxury);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_PublicInstitution {
                displayName = CSTRING(Cat_PublicInstitution);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Airport {
                displayName = CSTRING(Cat_Airport);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Port {
                displayName = CSTRING(Cat_Port);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Industrial {
                displayName = CSTRING(Cat_Industrial);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Road {
                displayName = CSTRING(Cat_Road);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class RequiresRoad {
                displayName = CSTRING(Arg_RequiresRoad_DisplayName);
                description = CSTRING(Arg_RequiresRoad_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class JitterRadius {
                displayName = CSTRING(Arg_JitterRadius_DisplayName);
                description = CSTRING(Arg_JitterRadius_Description);
                typeName = "NUMBER";
                defaultValue = 0;
            };
            class Cooldown {
                displayName = CSTRING(Arg_Cooldown_DisplayName);
                description = CSTRING(Arg_Cooldown_Description);
                typeName = "NUMBER";
                defaultValue = 300;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_SpawnPoint_Description);
            sync[] = {};
        };
    };

    class GVAR(moduleCustomMission): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_CustomMission_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleCustomMission);
        isGlobal = 0;
        isTriggerActivated = 0;

        class Arguments {
            class MissionTitle {
                displayName = CSTRING(Arg_MissionTitle_DisplayName);
                description = CSTRING(Arg_MissionTitle_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class MissionDescription {
                displayName = CSTRING(Arg_MissionDescription_DisplayName);
                description = CSTRING(Arg_MissionDescription_Description);
                typeName = "STRING";
                defaultValue = "";
            };
            class Cat_Residential {
                displayName = CSTRING(Cat_Residential);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Slums {
                displayName = CSTRING(Cat_Slums);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Luxury {
                displayName = CSTRING(Cat_Luxury);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_PublicInstitution {
                displayName = CSTRING(Cat_PublicInstitution);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Airport {
                displayName = CSTRING(Cat_Airport);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Port {
                displayName = CSTRING(Cat_Port);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Industrial {
                displayName = CSTRING(Cat_Industrial);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Cat_Road {
                displayName = CSTRING(Cat_Road);
                description = CSTRING(Arg_Category_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class Weight {
                displayName = CSTRING(Arg_Weight_DisplayName);
                description = CSTRING(Arg_Weight_Description);
                typeName = "NUMBER";
                defaultValue = 1;
            };
            class MissionCooldown {
                displayName = CSTRING(Arg_MissionCooldown_DisplayName);
                description = CSTRING(Arg_MissionCooldown_Description);
                typeName = "NUMBER";
                defaultValue = 0;
            };
            class AutoDispatch {
                displayName = CSTRING(Arg_AutoDispatch_DisplayName);
                description = CSTRING(Arg_AutoDispatch_Description);
                typeName = "BOOL";
                defaultValue = 1;
            };
            class CustomRequiresRoad {
                displayName = CSTRING(Arg_CustomRequiresRoad_DisplayName);
                description = CSTRING(Arg_CustomRequiresRoad_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class ClearRadius {
                displayName = CSTRING(Arg_ClearRadius_DisplayName);
                description = CSTRING(Arg_ClearRadius_Description);
                typeName = "NUMBER";
                defaultValue = 0;
            };
            class AlignProps {
                displayName = CSTRING(Arg_AlignProps_DisplayName);
                description = CSTRING(Arg_AlignProps_Description);
                typeName = "BOOL";
                defaultValue = 1;
            };
            class OnSpawnCode {
                displayName = CSTRING(Arg_OnSpawnCode_DisplayName);
                description = CSTRING(Arg_OnSpawnCode_Description);
                typeName = "STRING";
                defaultValue = "";
            };
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_CustomMission_Description);
            sync[] = {};
        };
    };

    class GVAR(moduleMissionDirector): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_MissionDirector_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleMissionDirector);
        isGlobal = 0;
        isTriggerActivated = 1;

        class Arguments {
            class DirectorEnabled {
                displayName = CSTRING(Arg_DirectorEnabled_DisplayName);
                description = CSTRING(Arg_DirectorEnabled_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class DirectorDispatchMode {
                displayName = CSTRING(Arg_DirectorDispatchMode_DisplayName);
                description = CSTRING(Arg_DirectorDispatchMode_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class Auto {
                        name = CSTRING(DispatchMode_Auto);
                        value = 0;
                    };
                    class Nearest {
                        name = CSTRING(DispatchMode_Nearest);
                        value = 1;
                    };
                    class Manual {
                        name = CSTRING(DispatchMode_Manual);
                        value = 2;
                    };
                };
            };
            class DirectorMaxActive {
                displayName = CSTRING(Arg_DirectorMaxActive_DisplayName);
                description = CSTRING(Arg_DirectorMaxActive_Description);
                typeName = "NUMBER";
                defaultValue = -1;
            };
            class DirectorInterval {
                displayName = CSTRING(Arg_DirectorInterval_DisplayName);
                description = CSTRING(Arg_DirectorInterval_Description);
                typeName = "NUMBER";
                defaultValue = -1;
            };
            class Scenario_wanted_vehicle {
                displayName = CSTRING(WantedVehicle_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class Scenario_reckless_driving {
                displayName = CSTRING(RecklessDriving_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class Scenario_drug_dealing {
                displayName = CSTRING(DrugDealing_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class Scenario_disturbance {
                displayName = CSTRING(Disturbance_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class Scenario_theft {
                displayName = CSTRING(Theft_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
            class Scenario_gang_shooting {
                displayName = CSTRING(GangShooting_Title);
                description = CSTRING(Arg_Scenario_Description);
                typeName = "NUMBER";
                class values {
                    class UseSetting {
                        name = CSTRING(Option_UseSetting);
                        value = -1;
                        default = 1;
                    };
                    class On {
                        name = CSTRING(Option_On);
                        value = 1;
                    };
                    class Off {
                        name = CSTRING(Option_Off);
                        value = 0;
                    };
                };
            };
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_MissionDirector_Description);
            sync[] = {};
        };
    };
};
