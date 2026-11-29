class Cfg3DEN {
    class Object {
        class AttributeCategories {
            class kolmip_attributes {
                displayName = CSTRING(Eden_AttributeCategory);
                collapsed = 1;

                class Attributes {
                    class kolmip_isPolice {
                        displayName = CSTRING(Eden_IsPolice_DisplayName);
                        tooltip = CSTRING(Eden_IsPolice_Description);
                        property = "kolmip_isPolice";
                        control = "Checkbox";
                        expression = QUOTE(if (isServer) then {[ARR_2(_this,_value)] call EFUNC(database,setConfiguredPolice)});
                        defaultValue = "(false)";
                        condition = "objectBrain";
                        typeName = "BOOL";
                    };

                    class kolmip_isDispatcher {
                        displayName = CSTRING(Eden_IsDispatcher_DisplayName);
                        tooltip = CSTRING(Eden_IsDispatcher_Description);
                        property = "kolmip_isDispatcher";
                        control = "Checkbox";
                        expression = QUOTE(if (isServer) then {[ARR_2(_this,_value)] call EFUNC(database,setConfiguredDispatcher)});
                        defaultValue = "(false)";
                        condition = "objectBrain";
                        typeName = "BOOL";
                    };

                    class kolmip_personStatus {
                        displayName = CSTRING(Eden_PersonStatus_DisplayName);
                        tooltip = CSTRING(Eden_PersonStatus_Description);
                        property = "kolmip_personStatus";
                        control = "Combo";
                        expression = QUOTE([ARR_2(_this,_value)] call EFUNC(database,setConfiguredPersonStatus));
                        defaultValue = "0";
                        condition = "objectBrain";
                        typeName = "NUMBER";
                        class Values {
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

                    class kolmip_isEMS {
                        displayName = CSTRING(Eden_IsEMS_DisplayName);
                        tooltip = CSTRING(Eden_IsEMS_Description);
                        property = "kolmip_isEMS";
                        control = "Checkbox";
                        expression = QUOTE(if (isServer) then {[ARR_2(_this,_value)] call EFUNC(database,setConfiguredEMS)});
                        defaultValue = "(false)";
                        condition = "objectBrain";
                        typeName = "BOOL";
                    };

                    class kolmip_dangerLevel {
                        displayName = CSTRING(Eden_DangerLevel_DisplayName);
                        tooltip = CSTRING(Eden_DangerLevel_Description);
                        property = "kolmip_dangerLevel";
                        control = "Combo";
                        expression = QUOTE([ARR_2(_this,_value)] call EFUNC(database,setConfiguredPersonDanger));
                        defaultValue = -1;
                        condition = "objectBrain";
                        typeName = "NUMBER";
                        class Values {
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

                    class kolmip_wantedReason {
                        displayName = CSTRING(Eden_WantedReason_DisplayName);
                        tooltip = CSTRING(Eden_WantedReason_Description);
                        property = "kolmip_wantedReason";
                        control = "Edit";
                        expression = QUOTE([ARR_2(_this,_value)] call EFUNC(database,setConfiguredPersonWantedReason));
                        defaultValue = "";
                        condition = "objectBrain";
                        typeName = "STRING";
                    };

                    class kolmip_vehicleType {
                        displayName = CSTRING(Eden_VehicleType_DisplayName);
                        tooltip = CSTRING(Eden_VehicleType_Description);
                        property = "kolmip_vehicleType";
                        control = "Combo";
                        expression = QUOTE(if (isServer) then {[ARR_2(_this,_value)] call EFUNC(database,setConfiguredVehicleType)});
                        defaultValue = "0";
                        condition = "objectVehicle";
                        typeName = "NUMBER";
                        class Values {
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
                };
            };
        };
    };
};
