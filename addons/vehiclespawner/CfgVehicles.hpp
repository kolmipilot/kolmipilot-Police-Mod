class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };

    class GVAR(moduleVehicleSpawner): Module_F {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(Module_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleVehicleSpawner);
        isGlobal = 1;
        isTriggerActivated = 1;

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_Description);
            sync[] = {"AnyStaticObject", "AnyVehicle", "AnyPerson"};
        };
    };
};
