private _wheels = ["HitLFWheel", "HitRFWheel", "HitLF2Wheel", "HitRF2Wheel"];
private _strips = { (T_base nearObjects ["kolmip_spikes_spikeStripDeployed", 60]) select { alive _x } };
player setPosATL T_base;
player setDir T_heading;

player addItem "kolmip_spikes_spikeStrip";
[{ [player] call kolmip_spikes_fnc_deploy }] call T_do;
["strip is deployed from the inventory", [{ (T_base nearObjects ["kolmip_spikes_spikeStripDeployed", 60]) isNotEqualTo [] }, 5] call T_wait] call T_check;
private _strip = (call _strips) param [0, objNull];
["item is used", !("kolmip_spikes_spikeStrip" in items player)] call T_check;
uiSleep 1;
["strip lies on the ground", abs ((getPosATL _strip) select 2) < 0.3 && {vectorUp _strip select 2 > 0.95}, str getPosATL _strip] call T_check;
[_strip, [1.6, 1.6, 1.1]] call T_view;
["kolczatka_model"] call T_shot;
["handle faces the officer", (_strip modelToWorld [-2.4, 0, 0]) distance2D player < ((_strip modelToWorld [2.4, 0, 0]) distance2D player)] call T_check;
[_strip, [-3.4, 0.9, 1]] call T_view;
["kolczatka_uchwyt"] call T_shot;
[_strip, [0.5, 0.6, 0.35]] call T_view;
["kolczatka_zblizenie"] call T_shot;

private _stripPosition = getPosATL _strip;
private _direction = getDir _strip;

// Pushes a car over the strip. The computer that owns the car moves it, as with a real driver.
private _drive = {
    params ["_strip", "_offset", "_speed", ["_playerDrives", false]];
    private _netId = [{
        params ["_strip", "_offset"];
        private _direction = getDir _strip;
        private _start = ((getPosATL _strip) getPos [14, _direction + 180]) getPos [_offset, _direction + 90];
        private _car = createVehicle ["C_Offroad_01_F", _start, [], 0, "CAN_COLLIDE"];
        _car setDir _direction;
        _car setPosATL _start;
        netId _car
    }, [_strip, _offset]] call T_onServer;
    uiSleep 1.5;
    private _car = objectFromNetId _netId;
    private _push = {
        params ["_car", "_speed"];
        [{
            params ["_arguments", "_handle"];
            _arguments params ["_car", "_speed", "_end"];
            if (isNull _car || {diag_tickTime > _end}) exitWith {
                [_handle] call CBA_fnc_removePerFrameHandler;
                if (!isNull _car) then { _car setVelocity [0, 0, 0] };
            };
            _car setVelocityModelSpace [0, _speed, (velocityModelSpace _car) select 2];
        }, 0, [_car, _speed, diag_tickTime + 30 / _speed]] call CBA_fnc_addPerFrameHandler;
    };
    if (_playerDrives) then {
        player moveInDriver _car;
        [{ local (_this select 0) }, 5, [_car]] call T_wait;
        uiSleep 0.5;
        [_push, [_car, _speed]] call T_do;
    } else {
        [_push, [_car, _speed]] call T_onServer;
    };
    uiSleep (30 / _speed + 1.5);
    _car
};
private _damages = { params ["_car"]; _wheels apply { _car getHitPointDamage _x } };

["kolmip_spikes_tyreResistChance", 0] call T_setGlobal;
["kolmip_spikes_reusableAfterHit", true] call T_setGlobal;
["kolmip_spikes_punctureAllWheels", false] call T_setGlobal;
private _car = [_strip, 0, 12] call _drive;
private _result = [_car] call _damages;
["all four tyres are punctured at 43 km/h", _result findIf { _x < 0.99 } == -1, str _result] call T_check;
[_car, [4, 4, 2]] call T_view;
["kolczatka_przebite_opony"] call T_shot;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;

_car = [_strip, 0, 40] call _drive;
_result = [_car] call _damages;
["all four tyres are punctured at 144 km/h", _result findIf { _x < 0.99 } == -1, str _result] call T_check;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;

_car = [_strip, 2.6, 12] call _drive;
_result = [_car] call _damages;
["only the wheels on the strip are punctured", { _x > 0.99 } count _result == 2, str _result] call T_check;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;

["kolmip_spikes_tyreResistChance", 100] call T_setGlobal;
_car = [_strip, 0, 12] call _drive;
_result = [_car] call _damages;
["resisting tyres are not punctured", _result findIf { _x > 0.8 } == -1, str _result] call T_check;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;

["kolmip_spikes_tyreResistChance", 10] call T_setGlobal;
private _counts = [0, 0, 0];
for "_i" from 1 to 1500 do {
    private _rolled = [objNull, ["a", "b", "c", "d"], []] call kolmip_spikes_fnc_rollWheelDamage;
    private _flat = { (_x select 1) == 1 } count _rolled;
    private _partial = count _rolled - _flat;
    _counts = _counts vectorAdd [_flat, _partial, 4 - _flat - _partial];
};
_counts = _counts vectorMultiply (100 / 6000);
["about 10% of the tyres resist", abs ((_counts select 0) - 90) < 2 && {(_counts select 1) > 3} && {(_counts select 2) > 3}, format ["punctured %1%4, partly damaged %2%4, intact %3%4", (_counts select 0) toFixed 1, (_counts select 1) toFixed 1, (_counts select 2) toFixed 1, "%"]] call T_check;

["cars do not move the strip", (getPosATL _strip) distance _stripPosition < 0.3, str ((getPosATL _strip) distance _stripPosition)] call T_check;
call T_viewEnd;
["kolmip_spikes_tyreResistChance", 0] call T_setGlobal;
_car = [_strip, 0, 12, true] call _drive;
_result = [_car] call _damages;
["player driver gets flat tyres", _result findIf { _x < 0.99 } == -1, str _result] call T_check;
moveOut player;
uiSleep 0.5;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;

player setPosATL (_stripPosition getPos [2, _direction]);
uiSleep 0.5;
[{ [_this select 0, player] call kolmip_spikes_fnc_pickup }, [_strip]] call T_do;
["strip returns to the inventory", [{ "kolmip_spikes_spikeStrip" in items player }, 5] call T_wait && {isNull _strip}] call T_check;

["kolmip_spikes_reusableAfterHit", false] call T_setGlobal;
player setPosATL T_base;
player setDir T_heading;
uiSleep 2;
[{ [player] call kolmip_spikes_fnc_deploy }] call T_do;
uiSleep 1;
_strip = (call _strips) param [0, objNull];
_car = [_strip, 0, 12] call _drive;
["single-use strip is spent after one vehicle", [{ !alive (_this select 0) }, 5, [_strip]] call T_wait] call T_check;
_result = [_car] call _damages;
["single-use strip still hits the rear wheels", _result findIf { _x < 0.99 } == -1, str _result] call T_check;
[{ deleteVehicle (_this select 0) }, [_car]] call T_onServer;
[{ deleteVehicle (_this select 0) }, [_strip]] call T_onServer;
["kolmip_spikes_reusableAfterHit", true] call T_setGlobal;
["kolmip_spikes_tyreResistChance", 10] call T_setGlobal;
