class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };

    class GVAR(moduleImpound): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_Impound);
        category = "kolmip";
        function = QFUNC(moduleImpound);
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 1;
        class Arguments {
            class Radius {
                displayName = CSTRING(Module_Radius);
                description = CSTRING(Module_Radius_Description);
                typeName = "NUMBER";
                defaultValue = 25;
            };
        };
        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_Impound_Description);
            sync[] = {};
        };
    };
};
