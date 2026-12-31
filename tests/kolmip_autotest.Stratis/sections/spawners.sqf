player setPosATL T_base;
// Vehicle spawner
private _netId = [{
    params ["_position"];
    private _logic = (createGroup sideLogic) createUnit ["Logic", _position, [], 0, "CAN_COLLIDE"];
    private _template = createVehicle ["C_Offroad_01_F", _position getPos [40, 0], [], 0, "NONE"];
    T_spawned = [_logic, _template] call kolmip_vehiclespawner_fnc_spawnVehicleServer;
    deleteVehicle _template;
    netId T_spawned
}, [T_base getPos [12, T_heading]]] call T_onServer;
uiSleep 1;
["vehicle spawner creates a copy", _netId isEqualType "" && {!isNull objectFromNetId _netId}] call T_check;
[objectFromNetId _netId, [6, 6, 3]] call T_view;
["spawner_pojazdow"] call T_shot;
call T_viewEnd;
[{ deleteVehicle T_spawned }] call T_onServer;

// Civilian spawner
private _center = T_base getPos [120, T_heading];
private _spawnerId = [{
    params ["_center"];
    private _logic = (createGroup sideLogic) createUnit ["Logic", _center, [], 0, "CAN_COLLIDE"];
    { _logic setVariable _x } forEach [["CivilianCount", 5], ["VehicleCount", 0], ["WaypointCount", 2], ["MinPlayerSpawnDistance", 20], ["objectArea", [60, 60, 0, false]]];
    private _template = (createGroup [civilian, true]) createUnit ["C_man_1", _center, [], 0, "NONE"];
    [_logic, [_template], true] call kolmip_civilianspawner_fnc_moduleCivilianSpawner;
    netId _logic
}, [_center]] call T_onServer;
["civilian spawner keeps five people", [{
    params ["_center"];
    { !isPlayer _x && {alive _x} && {_x distance2D _center < 120} } count allUnits >= 5
}, 40, [_center]] call T_wait] call T_check;
[_center, [35, 35, 18]] call T_view;
["spawner_cywilow"] call T_shot;
[{
    kolmip_civilianspawner_spawners = createHashMap;
    { if (!isPlayer _x && {side group _x isEqualTo civilian}) then { deleteVehicle _x } } forEach allUnits;
}] call T_onServer;
