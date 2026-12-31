// A road at least 300 m away from the runway test area
private _roads = (T_base nearRoads 2500) select { _x distance2D T_base > 300 && {count (roadsConnectedTo _x) == 2} };
if (_roads isEqualTo []) exitWith { ["road for the interventions was found", false] call T_check };
private _position = getPosATL (_roads select floor (count _roads / 2));

private _pointId = [{
    params ["_position"];
    private _logic = (createGroup sideLogic) createUnit ["Logic", _position, [], 0, "CAN_COLLIDE"];
    _logic setVariable ["AnyLocation", true];
    _logic setVariable ["Cooldown", 0];
    [_logic, [], true] call kolmip_missions_fnc_moduleMissionSpawnPoint;
    _logic getVariable ["kolmip_missions_spawnPointId", ""]
}, [_position]] call T_onServer;
["spawn point is registered", _pointId isEqualType "" && {_pointId isNotEqualTo ""}] call T_check;
["kolmip_missions_cleanupDelay", 0] call T_setGlobal;
private _reckless = 0;
for "_i" from 1 to 10 do {
    private _isSpawned = [{
        private _data = [kolmip_missions_spawnPoints get (_this select 0), createHashMap, [] call kolmip_missions_fnc_getClassPoolsServer] call kolmip_missions_fnc_spawnRecklessDrivingServer;
        if (count _data > 0) then { [_data get "objects", _data get "groups"] call kolmip_missions_fnc_deleteEntitiesServer };
        count _data > 0
    }, [_pointId]] call T_onServer;
    if (_isSpawned) then { _reckless = _reckless + 1 };
    // Deleted vehicles block the road until the next frames.
    uiSleep 0.5;
};
["reckless driving finds a route ten times out of ten", _reckless isEqualTo 10, str _reckless] call T_check;
["twenty generated vehicles get a plate", [{
    private _car = createVehicle ["C_Offroad_01_F", _this select 0, [], 50, "NONE"];
    private _registered = 0;
    for "_i" from 1 to 20 do {
        if (([_car] call kolmip_missions_fnc_registerVehicleServer) isNotEqualTo "") then { _registered = _registered + 1 };
    };
    deleteVehicle _car;
    _registered == 20
}, [T_base]] call T_onServer] call T_check;

{
    _x params ["_scenario", "_minPeople"];
    player setPosATL T_base;
    private _missionId = [{
        params ["_scenario", "_pointId"];
        private _definition = kolmip_missions_defaultMissionDefs getOrDefault [_scenario, createHashMap];
        [_definition, kolmip_missions_spawnPoints get _pointId] call kolmip_missions_fnc_spawnMissionServer
    }, [_scenario, _pointId]] call T_onServer;
    private _spawned = _missionId isEqualType "" && {_missionId isNotEqualTo ""};
    [format ["%1: spawns", _scenario], _spawned] call T_check;
    if (_spawned) then {
        uiSleep 3;
        private _info = [{
            private _mission = kolmip_missions_activeMissions getOrDefault [_this select 0, createHashMap];
            private _objects = (_mission getOrDefault ["objects", []]) select { !isNull _x };
            [
                { _x isKindOf "CAManBase" && {alive _x} } count _objects,
                (["incidents", _mission getOrDefault ["incidentId", ""]] call kolmip_database_fnc_getRecordServer) getOrDefault ["status", ""],
                _objects apply { netId _x }
            ]
        }, [_missionId]] call T_onServer;
        _info params [["_people", 0], ["_status", ""], ["_netIds", []]];
        [format ["%1: people are alive", _scenario], _people >= _minPeople, str _people] call T_check;
        [format ["%1: incident is reported", _scenario], _status in ["Open", "In Progress"], _status] call T_check;

        private _target = objectFromNetId (_netIds param [0, ""]);
        if (!isNull _target) then {
            // The player has to be near, otherwise the scene is not drawn in detail.
            player setPosATL ((getPosATL _target) getPos [80, 0]);
            uiSleep 1;
            [_target, [6, 6, 3.5]] call T_view;
            [format ["interwencja_%1", _scenario]] call T_shot;
            call T_viewEnd;
            player setPosATL ((getPosATL _target) getPos [20, 0]);
        };
        [format ["%1: reacts to the arrival of police", _scenario], [{
            [{ (kolmip_missions_activeMissions getOrDefault [_this select 0, createHashMap]) getOrDefault ["arrived", false] }, _this] call T_onServer
        }, 10, [_missionId]] call T_wait] call T_check;
        if (_scenario isEqualTo "gang_shooting") then {
            uiSleep 2;
            [_target, [8, 8, 5]] call T_view;
            ["interwencja_strzelanina_po_przyjezdzie"] call T_shot;
            call T_viewEnd;
        };

        [{ [_this select 0] call kolmip_missions_fnc_resolveMissionServer }, [_missionId]] call T_onServer;
        player setPosATL T_base;
        [{ { private _unit = objectFromNetId _x; if (!isNull _unit && {_unit distance2D (_this select 1) < 400}) then { _unit setPosATL (_this select 0) } } forEach (_this select 2) }, [_position, T_base, _netIds]] call T_onServer;
        [format ["%1: is cleaned up", _scenario], [{
            [{ !((_this select 0) in kolmip_missions_activeMissions) && {(_this select 1) findIf { !isNull objectFromNetId _x } == -1} }, _this] call T_onServer
        }, 20, [_missionId, _netIds]] call T_wait] call T_check;
        private _left = [{
            private _holders = nearestObjects [_this select 0, ["WeaponHolder", "WeaponHolderSimulated"], 60];
            private _content = _holders apply { [typeOf _x, getWeaponCargo _x select 0, getBackpackCargo _x select 0, getItemCargo _x select 0] };
            { deleteVehicle _x } forEach _holders;
            _content
        }, [_position]] call T_onServer;
        [format ["%1: leaves nothing on the ground", _scenario], _left isEqualTo [], str _left] call T_check;
    };
} forEach [["wanted_vehicle", 1], ["reckless_driving", 1], ["drug_dealing", 2], ["disturbance", 2], ["theft", 1], ["gang_shooting", 2]];

["kolmip_missions_cleanupDelay", 120] call T_setGlobal;
["director replaces the settings", [{
    private _logic = (createGroup sideLogic) createUnit ["Logic", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _logic setVariable ["DirectorMaxActive", 7];
    [_logic, [], true] call kolmip_missions_fnc_moduleMissionDirector;
    private _value = ["maxActive", 2] call kolmip_missions_fnc_getSettingServer;
    [_logic, [], false] call kolmip_missions_fnc_moduleMissionDirector;
    _value == 7
}] call T_onServer] call T_check;
T_pointId = _pointId;
