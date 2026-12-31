#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes server-side database storage and registers network event handlers.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call FUNC(initServer);
 *
 * Public: No
 */

if (!isServer) exitWith {};

// Initialize tables storage in missionNamespace
GVAR(tables) = createHashMap;

GVAR(subscribers) = createHashMap;
GVAR(pendingChanges) = createHashMap;
GVAR(stats) = [0, 0];

// Core tables: name, primary key, indexed fields, searched fields, fields sent in search results
[
    "persons", "id",
    ["uid", "netId"],
    ["id", "fullName", "wantedReason", "notes", "vehicles"],
    ["id", "fullName", "isWanted", "isPolice", "isEMS"]
] call FUNC(createTableServer);
[
    "vehicles", "vehicleId",
    ["plate", "netId"],
    ["vehicleId", "plate", "displayName", "className", "ownerName", "wantedReason", "notes"],
    ["vehicleId", "plate", "displayName", "className", "ownerName", "isWanted", "isTowed", "vehicleType", "isPolice", "isEMS"]
] call FUNC(createTableServer);

[
    "incidents", "id",
    [],
    ["id", "title"],
    ["id", "title", "status"]
] call FUNC(createTableServer);

// Requests sent by clients
{
    _x call EFUNC(common,addRequestHandler);
} forEach [
    [QGVAR(queryServer), LINKFUNC(handleQueryServer)],
    [QGVAR(getRecordServer), LINKFUNC(handleGetRecordServer)],
    [QGVAR(patchRecordServer), LINKFUNC(handlePatchRecordServer)],
    [QGVAR(addCrimeServer), LINKFUNC(handleAddCrimeServer)],
    [QGVAR(registerUnitServer), LINKFUNC(handleRegisterUnitServer)],
    [QGVAR(registerVehicleServer), LINKFUNC(handleRegisterVehicleServer)],
    [QGVAR(subscribeServer), LINKFUNC(handleSubscribeServer)],
    [QGVAR(syncPlayerServer), LINKFUNC(handleSyncPlayerServer)]
];

addMissionEventHandler ["PlayerDisconnected", {
    params ["", "", "", "", "_owner"];
    GVAR(subscribers) deleteAt _owner;
}];

// Roles and database identity follow a player to the new body.
addMissionEventHandler ["EntityRespawned", {
    params ["_newUnit", "_oldUnit"];
    [_newUnit, _oldUnit] call FUNC(transferPerson);
}];

private _pendingPersons = missionNamespace getVariable [QGVAR(pendingPersonRegistrations), []];
missionNamespace setVariable [QGVAR(pendingPersonRegistrations), []];
{
    _x call FUNC(registerConfiguredPerson);
} forEach _pendingPersons;

private _pendingVehicles = missionNamespace getVariable [QGVAR(pendingVehicleRegistrations), []];
missionNamespace setVariable [QGVAR(pendingVehicleRegistrations), []];
{
    _x call FUNC(registerVehicleServer);
} forEach _pendingVehicles;

if (GVAR(debug)) then {
    ["Database server backend initialized successfully."] call FUNC(log);
};
