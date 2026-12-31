#include "..\script_component.hpp"
/*
 * Description: Spawns one wanted civilian vehicle and driver on a nearby road.
 * Arguments: spawn point, mission definition, class pools <ARRAY>
 * Return Value: Mission payload or empty hashmap on failure <HASHMAP>
 */
if (!isServer || {isNil QEGVAR(database,tables)}) exitWith { createHashMap };

params ["_spawnPoint", "_missionDef", "_classPools"];
private _vehicles = (_classPools getOrDefault ["vehicles", []]) select { isClass (configFile >> "CfgVehicles" >> _x) };
private _civilians = (_classPools getOrDefault ["civilians", []]) select { isClass (configFile >> "CfgVehicles" >> _x) };
if (_vehicles isEqualTo [] || {_civilians isEqualTo []}) exitWith { createHashMap };

private _roadResult = [
    _spawnPoint getOrDefault ["pos", [0, 0, 0]],
    _spawnPoint getOrDefault ["dir", 0],
    _spawnPoint getOrDefault ["roadRadius", DEFAULT_ROAD_SEARCH_RADIUS]
] call FUNC(findSafeVehiclePosServer);
if (_roadResult isEqualTo []) exitWith { createHashMap };
_roadResult params ["_pos", "_dir", "_road"];

private _group = createGroup [civilian, true];
if (isNull _group) exitWith { createHashMap };
private _vehicle = createVehicle [selectRandom _vehicles, _pos, [], 0, "NONE"];
if (isNull _vehicle) exitWith {
    deleteGroup _group;
    createHashMap
};
_vehicle setDir _dir;
_vehicle setPosATL _pos;
private _driver = _group createUnit [selectRandom _civilians, _pos, [], 0, "NONE"];
if (!isNull _driver) then {
    _driver moveInDriver _vehicle;
};
if (isNull _driver || {driver _vehicle isNotEqualTo _driver}) exitWith {
    if (!isNull _driver) then { deleteVehicle _driver; };
    deleteVehicle _vehicle;
    deleteGroup _group;
    createHashMap
};

private _reasons = [
    [LSTRING(WantedVehicle_Reason_Court), 4],
    [LSTRING(WantedVehicle_Reason_Fines), 2],
    [LSTRING(WantedVehicle_Reason_Probation), 5],
    [LSTRING(WantedVehicle_Reason_Theft), 6],
    [LSTRING(WantedVehicle_Reason_Trespass), 3],
    [LSTRING(WantedVehicle_Reason_Disorder), 3]
];
private _profile = selectRandom _reasons;
_profile params ["_reasonKey", "_danger"];
private _reason = localize _reasonKey;
[_driver, _danger] call EFUNC(database,setConfiguredPersonDanger);
private _registered = [_driver, 2, _reason] call EFUNC(database,registerConfiguredPerson);
private _personId = _driver getVariable [QEGVAR(database,personId), ""];
if (!_registered || {_personId isEqualTo ""}) exitWith {
    deleteVehicle _driver;
    deleteVehicle _vehicle;
    deleteGroup _group;
    createHashMap
};

// Vanilla plate text is not necessarily unique. Register a unique project plate.
private _vehicleResult = [false, ""];
private _plate = "";
for "_attempt" from 1 to 5 do {
    _plate = format ["K-%1", floor (random 10000000)];
    _vehicleResult = [
        _vehicle, _plate, _personId, true, localize LSTRING(WantedVehicle_Reason_Linked), "", "civilian"
    ] call EFUNC(database,registerVehicleServer);
    if (_vehicleResult select 0) exitWith {};
};
if !(_vehicleResult select 0) exitWith {
    ["persons", _personId] call EFUNC(database,deleteRecordServer);
    deleteVehicle _driver;
    deleteVehicle _vehicle;
    deleteGroup _group;
    createHashMap
};
_vehicle setPlateNumber _plate;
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
_group setBehaviour "SAFE";
_group setSpeedMode "LIMITED";
if (count _waypointPositions >= 2) then {
    {
        private _wp = _group addWaypoint [_x, 0];
        _wp setWaypointType "MOVE";
        _wp setWaypointSpeed "LIMITED";
        _wp setWaypointBehaviour "SAFE";
    } forEach _waypointPositions;
    private _cycle = _group addWaypoint [_waypointPositions select 0, 0];
    _cycle setWaypointType "CYCLE";
} else {
    doStop _driver;
};

createHashMapFromArray [
    ["objects", [_vehicle, _driver]],
    ["groups", [_group]],
    ["pos", _pos],
    ["data", createHashMapFromArray [
        ["personId", _personId],
        ["vehicleId", _vehicleResult select 1]
    ]]
]
