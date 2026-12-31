#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Registers the built-in interventions.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer) exitWith {};
{
    _x params ["_id", "_categories", "_requiresRoad", "_title", "_description", "_spawnFn", ["_onArrivalFn", {}], ["_tickFn", {}]];
    [createHashMapFromArray [
        ["id", _id],
        ["categories", _categories],
        ["requiresRoad", _requiresRoad],
        ["weight", 1],
        ["title", _title],
        ["description", _description],
        ["spawnFn", _spawnFn],
        ["onArrivalFn", _onArrivalFn],
        ["tickFn", _tickFn],
        ["enabledSetting", format ["enableDefault_%1", _id]]
    ]] call FUNC(registerDefaultMissionServer);
} forEach [
    [
        "wanted_vehicle", [], true,
        LSTRING(WantedVehicle_Title), LSTRING(WantedVehicle_Description),
        LINKFUNC(spawnWantedVehicleServer)
    ],
    [
        "reckless_driving", [], true,
        LSTRING(RecklessDriving_Title), LSTRING(RecklessDriving_Description),
        LINKFUNC(spawnRecklessDrivingServer), {}, LINKFUNC(tickRecklessDrivingServer)
    ],
    [
        "drug_dealing", ["slums", "port", "industrial", "residential"], false,
        LSTRING(DrugDealing_Title), LSTRING(DrugDealing_Description),
        LINKFUNC(spawnDrugDealingServer), LINKFUNC(reactToArrivalServer)
    ],
    [
        "disturbance", ["public_institution", "residential", "airport", "port"], false,
        LSTRING(Disturbance_Title), LSTRING(Disturbance_Description),
        LINKFUNC(spawnDisturbanceServer), {}, LINKFUNC(tickDisturbanceServer)
    ],
    [
        "theft", ["luxury", "residential", "airport", "port"], false,
        LSTRING(Theft_Title), LSTRING(Theft_Description),
        LINKFUNC(spawnTheftServer), LINKFUNC(reactToArrivalServer)
    ],
    [
        "gang_shooting", ["slums", "port", "industrial"], false,
        LSTRING(GangShooting_Title), LSTRING(GangShooting_Description),
        LINKFUNC(spawnGangShootingServer), LINKFUNC(startGangShootingServer), LINKFUNC(tickGangShootingServer)
    ]
];
