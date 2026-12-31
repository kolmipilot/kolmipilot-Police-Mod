#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        author = AUTHOR;
        authors[] = {"kolmipilot"};
        url = ECSTRING(Main,Url);
        name = COMPONENT_NAME;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "kolmip_main",
            "kolmip_common",
            "kolmip_database",
            "kolmip_interactions",
            "kolmip_tablet",
            "A3_Modules_F",
            "cba_xeh",
            "cba_settings",
            "cba_events"
        };
        units[] = {
            QGVAR(moduleCustomMission),
            QGVAR(moduleMissionDirector),
            QGVAR(moduleMissionSpawnPoint)
        };
        weapons[] = {};
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
