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
};
