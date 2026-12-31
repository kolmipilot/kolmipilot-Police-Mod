#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Spawns one wanted civilian vehicle and driver on a nearby road.
 * Arguments: spawn point, mission definition, class pools <ARRAY>
 * Return Value: Mission payload or empty hashmap on failure <HASHMAP>
 */

if (!isServer || {isNil QEGVAR(database,tables)}) exitWith { createHashMap };

params ["_spawnPoint", "_missionDef", "_classPools"];

private _created = [_spawnPoint, _classPools getOrDefault ["vehicles", []]] call FUNC(createVehicleServer);
if (_created isEqualTo []) exitWith { createHashMap };
_created params ["_vehicle", "_road"];

private _driver = [selectRandom (_classPools get "civilians"), getPosATL _vehicle] call FUNC(createUnitServer);
_driver moveInDriver _vehicle;
private _group = group _driver;
if (isNull _driver || {driver _vehicle isNotEqualTo _driver}) exitWith {
    [[_driver, _vehicle], [_group]] call FUNC(deleteEntitiesServer);
    createHashMap
};

// Reason and danger level
(selectRandomWeighted [
    [LSTRING(WantedVehicle_Reason_Court), 4], 1,
    [LSTRING(WantedVehicle_Reason_Fines), 2], 1,
    [LSTRING(WantedVehicle_Reason_Probation), 5], 1,
    [LSTRING(WantedVehicle_Reason_Theft), 6], 1,
    [LSTRING(WantedVehicle_Reason_Trespass), 3], 1,
    [LSTRING(WantedVehicle_Reason_Disorder), 3], 1,
    [LSTRING(WantedVehicle_Reason_JuryDuty), 2], 0.5,
    [LSTRING(WantedVehicle_Reason_ChildSupport), 3], 0.7,
    [LSTRING(WantedVehicle_Reason_Contempt), 4], 0.5,
    [LSTRING(WantedVehicle_Reason_Intoxication), 2], 0.7,
    [LSTRING(WantedVehicle_Reason_Battery), 7], 0.5,
    [LSTRING(WantedVehicle_Reason_Shooting), 9], 0.3,
    [LSTRING(WantedVehicle_Reason_SexualAssault), 8], 0.2,
    [LSTRING(WantedVehicle_Reason_Murder), 10], 0.2
]) params ["_reason", "_danger"];

private _registered = [_driver, _danger, "wanted_vehicle", false, _reason] call FUNC(configureSuspectServer);
private _personId = _driver getVariable [QEGVAR(database,personId), ""];
private _vehicleId = "";
if (_registered && _personId isNotEqualTo "") then {
    _vehicleId = [_vehicle, _personId, LSTRING(WantedVehicle_Reason_Linked)] call FUNC(registerVehicleServer);
};
if (_vehicleId isEqualTo "") exitWith {
    [[_driver, _vehicle], [_group]] call FUNC(deleteEntitiesServer);
    createHashMap
};
_vehicle forceFollowRoad true;

// Follow connected road segments and cycle through the sampled positions.
private _visited = [_road];
private _current = _road;
private _waypointPositions = [];
for "_step" from 1 to 12 do {
    private _next = (roadsConnectedTo _current) select {!(_x in _visited)};
    if (_next isEqualTo []) exitWith {};
    _current = selectRandom _next;
    _visited pushBack _current;
    if (_step mod 3 == 0) then {
        _waypointPositions pushBack (getPosATL _current);
    };
};
if (count _waypointPositions >= 2) then {
    [_group, _waypointPositions, "LIMITED", "SAFE"] call FUNC(setLoopRouteServer);
} else {
    doStop _driver;
};

createHashMapFromArray [
    ["objects", [_vehicle, _driver]],
    ["groups", [_group]],
    ["pos", getPosATL _vehicle]
]
