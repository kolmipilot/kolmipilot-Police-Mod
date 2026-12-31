private _create = {
    params ["_plate"];
    private _netId = [{
        params ["_position", "_plate", "_ownerId"];
        private _car = createVehicle ["C_SUV_01_F", _position, [], 0, "NONE"];
        [_car, _plate, _ownerId] call kolmip_database_fnc_registerVehicleServer;
        netId _car
    }, [T_base getPos [6, T_heading], _plate, player getVariable ["kolmip_database_personId", ""]]] call T_onServer;
    uiSleep 1;
    objectFromNetId _netId
};
private _record = {
    params ["_vehicleId"];
    [{ ["vehicles", _this select 0] call kolmip_database_fnc_getRecordServer }, [_vehicleId]] call T_onServer
};
player setPosATL T_base;
player setDir T_heading;
["kolmip_towing_delay", 4] call T_setGlobal;

// Without a police car park the vehicle is removed.
private _car = ["TOW-1"] call _create;
private _vehicleId = _car getVariable ["kolmip_database_vehicleId", ""];
["empty vehicle can be towed", [player, _car] call kolmip_towing_fnc_canTow] call T_check;
[{ [_this select 0, "parking"] call kolmip_towing_fnc_requestTow }, [_car]] call T_do;
uiSleep 1;
["odholowanie_zgloszenie"] call T_shot;
["vehicle is locked while the tow truck is on its way", [{ locked (_this select 0) == 2 }, 10, [_car]] call T_wait] call T_check;
["vehicle is removed", [{ isNull (_this select 0) }, 12, [_car]] call T_wait] call T_check;
private _data = [_vehicleId] call _record;
["reason is saved in the database", (_data getOrDefault ["isTowed", false]) && {(_data getOrDefault ["towReason", ""]) isNotEqualTo ""}, str [_data getOrDefault ["towReason", ""], _data getOrDefault ["towedBy", ""], _data getOrDefault ["towedAt", ""]]] call T_check;

// With a police car park the vehicle stands there.
private _parkPosition = T_base getPos [60, T_heading];
[{ kolmip_towing_impounds pushBack [_this select 0, 0, 25] }, [_parkPosition]] call T_onServer;
_car = ["TOW-2"] call _create;
_vehicleId = _car getVariable ["kolmip_database_vehicleId", ""];
[{ [_this select 0, "evidence"] call kolmip_towing_fnc_requestTow }, [_car]] call T_do;
["vehicle stands in the car park", [{ (_this select 0) getVariable ["kolmip_towing_isTowed", false] && {(_this select 0) distance2D (_this select 1) < 45} }, 20, [_car, _parkPosition]] call T_wait] call T_check;
[_car, [5, 5, 2.5]] call T_view;
["odholowanie_parking"] call T_shot;
call T_viewEnd;

[{ [player] call kolmip_tablet_fnc_openTablet; [2] call kolmip_tablet_fnc_setTab }] call T_do;
uiSleep 2;
["odholowanie_tablet"] call T_shot;
closeDialog 0;

player setPosATL ((getPosATL _car) getPos [4, 90]);
uiSleep 1;
[{ ["kolmip_towing_release", [player, _this select 0]] call kolmip_common_fnc_sendServerRequest }, [_car]] call T_do;
["vehicle can be released", [{ !((_this select 0) getVariable ["kolmip_towing_isTowed", false]) && {locked (_this select 0) == 0} }, 6, [_car]] call T_wait] call T_check;
[{ deleteVehicle (_this select 0); kolmip_towing_impounds = []; true }, [_car]] call T_onServer;
["kolmip_towing_delay", 30] call T_setGlobal;
