if (isNil "T_pointId") exitWith { ["spawn point from the previous section exists", false] call T_check };
player setPosATL T_base;
private _count = [{
    params ["_position"];
    private _logic = (createGroup sideLogic) createUnit ["Logic", _position, [], 0, "CAN_COLLIDE"];
    { _logic setVariable _x } forEach [["AnyLocation", true], ["MissionTitle", "Scena testowa"], ["MissionDescription", "Opis"], ["OnSpawnCode", "T_spawnCode = count (_this select 3)"]];
    private _car = createVehicle ["C_Van_01_transport_F", _position getPos [6, 0], [], 0, "NONE"];
    private _group = createGroup [civilian, true];
    private _driver = _group createUnit ["C_man_1", _position, [], 3, "NONE"];
    _driver moveInDriver _car;
    private _walker = _group createUnit ["C_man_p_beggar_F", _position, [], 3, "NONE"];
    private _prop = createVehicle ["Land_CampingTable_F", _position getPos [3, 90], [], 0, "NONE"];
    [_logic, [_driver, _walker, _car, _prop]] call kolmip_missions_fnc_captureTemplateServer;
    count kolmip_missions_customTemplates
}, [T_base getPos [40, T_heading]]] call T_onServer;
["scene is saved as a template", _count isEqualTo 1, str _count] call T_check;

private _result = [{
    params ["_pointId"];
    private _template = kolmip_missions_customTemplates get (keys kolmip_missions_customTemplates select 0);
    private _missionId = [_template, kolmip_missions_spawnPoints get _pointId] call kolmip_missions_fnc_spawnMissionServer;
    private _objects = (kolmip_missions_activeMissions getOrDefault [_missionId, createHashMap]) getOrDefault ["objects", []];
    [_missionId, _objects apply { netId _x }, { !isNull objectParent _x } count _objects, missionNamespace getVariable ["T_spawnCode", -1]]
}, [T_pointId]] call T_onServer;
_result params [["_missionId", ""], ["_netIds", []], ["_seated", 0], ["_code", -1]];
["scene is rebuilt at the spawn point", _missionId isNotEqualTo "" && {count _netIds == 4}, str count _netIds] call T_check;
["driver sits in the vehicle", _seated == 1, str _seated] call T_check;
["code after the spawn runs", _code == 2, str _code] call T_check;
uiSleep 1;
private _target = objectFromNetId (_netIds param [0, ""]);
if (!isNull _target) then {
    player setPosATL ((getPosATL _target) getPos [60, 0]);
    uiSleep 2;
    [_target, [9, 9, 5]] call T_view;
    ["misja_wlasna"] call T_shot;
    call T_viewEnd;
    player setPosATL T_base;
};
[{ [_this select 0] call kolmip_missions_fnc_cleanupMissionServer }, [_missionId]] call T_onServer;
