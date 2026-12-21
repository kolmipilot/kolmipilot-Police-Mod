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
            "A3_Modules_F",
            "A3_Modules_F_Intel",
            "cba_xeh",
            "cba_keybinding",
            "cba_settings",
            "cba_events",
            "ace_interact_menu"
        };
        units[] = {
            QGVAR(policeTabletItem),
            QGVAR(moduleRegisterVehicle),
            QGVAR(moduleConfigurePerson),
            QGVAR(moduleZeusConfigurePerson),
            QGVAR(moduleZeusRegisterVehicle),
            QGVAR(moduleCreateDispatchIncident),
            QGVAR(modulePrisonArea)
        };
        weapons[] = {
            QGVAR(policeTablet)
        };
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"
#include "Cfg3DEN.hpp"
#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"
#include "UI\dialog.hpp"
#include "UI\RscAttributes.hpp"
