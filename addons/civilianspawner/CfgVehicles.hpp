class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class ModuleDescription;
    };

    class GVAR(moduleCivilianSpawner): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_Spawner_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleCivilianSpawner);
        isGlobal = 0;
        isTriggerActivated = 1;
        canSetArea = 1;
        canSetAreaShape = 1;

        class Arguments {
            class CivilianCount {
                displayName = CSTRING(Arg_CivilianCount_DisplayName);
                description = CSTRING(Arg_CivilianCount_Description);
                typeName = "NUMBER";
                defaultValue = 10;
            };
            class VehicleCount {
                displayName = CSTRING(Arg_VehicleCount_DisplayName);
                description = CSTRING(Arg_VehicleCount_Description);
                typeName = "NUMBER";
                defaultValue = 3;
            };
            class WaypointCount {
                displayName = CSTRING(Arg_WaypointCount_DisplayName);
                description = CSTRING(Arg_WaypointCount_Description);
                typeName = "NUMBER";
                defaultValue = 3;
                class values {
                    class W1 {
                        name = "1";
                        value = 1;
                    };
                    class W2 {
                        name = "2";
                        value = 2;
                    };
                    class W3 {
                        name = "3";
                        value = 3;
                    };
                    class W4 {
                        name = "4";
                        value = 4;
                    };
                    class W5 {
                        name = "5";
                        value = 5;
                    };
                    class W6 {
                        name = "6";
                        value = 6;
                    };
                    class W7 {
                        name = "7";
                        value = 7;
                    };
                    class W8 {
                        name = "8";
                        value = 8;
                    };
                    class W9 {
                        name = "9";
                        value = 9;
                    };
                    class W10 {
                        name = "10";
                        value = 10;
                    };
                };
            };
            class SpawnOnlyWhenPlayerInRange {
                displayName = CSTRING(Arg_SpawnOnlyWhenPlayerInRange_DisplayName);
                description = CSTRING(Arg_SpawnOnlyWhenPlayerInRange_Description);
                typeName = "BOOL";
                defaultValue = 0;
            };
            class PlayerDetectionRange {
                displayName = CSTRING(Arg_PlayerDetectionRange_DisplayName);
                description = CSTRING(Arg_PlayerDetectionRange_Description);
                typeName = "NUMBER";
                defaultValue = 250;
            };
            class MinPlayerSpawnDistance {
                displayName = CSTRING(Arg_MinPlayerSpawnDistance_DisplayName);
                description = CSTRING(Arg_MinPlayerSpawnDistance_Description);
                typeName = "NUMBER";
                defaultValue = 100;
            };
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_Spawner_Description);
            sync[] = {"AnyPerson", "AnyVehicle", QGVAR(moduleCivilianPoint)};
        };
    };

    class GVAR(moduleCivilianPoint): Module_F {
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(Module_Point_DisplayName);
        category = "kolmip";
        function = QFUNC(moduleCivilianPoint);
        isGlobal = 0;
        isTriggerActivated = 0;

        class Arguments {
            class PointType {
                displayName = CSTRING(Arg_PointType_DisplayName);
                description = CSTRING(Arg_PointType_Description);
                typeName = "NUMBER";
                defaultValue = 2;
                class values {
                    class TargetPoint {
                        name = CSTRING(PointType_Target);
                        value = 0;
                    };
                    class Waypoint {
                        name = CSTRING(PointType_Waypoint);
                        value = 1;
                    };
                    class Both {
                        name = CSTRING(PointType_Both);
                        value = 2;
                    };
                };
            };
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Module_Point_Description);
            sync[] = {QGVAR(moduleCivilianSpawner)};
        };
    };
};
