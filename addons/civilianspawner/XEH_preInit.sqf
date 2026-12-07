#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

if (isServer) then {
    GVAR(spawners) = createHashMap;
    GVAR(points) = [];
    GVAR(spawnQueue) = [];
    GVAR(spawnPFH) = -1;
    GVAR(despawnQueue) = [];
    GVAR(despawnPFH) = -1;
    GVAR(monitorPFH) = -1;
};

ADDON = true;
