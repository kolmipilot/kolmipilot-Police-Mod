#include "..\script_component.hpp"
/*
 * Description: Registers the wanted vehicle intervention.
 */
if (!isServer) exitWith { false };

[createHashMapFromArray [
    ["id", "wanted_vehicle"],
    ["categories", []],
    ["requiresRoad", true],
    ["weight", 1],
    ["title", LSTRING(WantedVehicle_Title)],
    ["description", LSTRING(WantedVehicle_Description)],
    ["spawnFn", LINKFUNC(spawnWantedVehicleServer)],
    ["cleanupFn", LINKFUNC(cleanupWantedVehicleServer)],
    ["autoDispatch", true]
]] call FUNC(registerDefaultMissionServer)
