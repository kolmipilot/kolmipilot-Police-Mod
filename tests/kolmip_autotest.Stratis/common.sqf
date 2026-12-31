// Helpers shared by the server and the client.

// Server settings that make the results repeatable.
if (isServer) then {
    setDate [2035, 6, 24, 12, 0];
    0 setOvercast 0;
    0 setFog 0;
    forceWeatherChange;
    kolmip_missions_enabled = false;
    publicVariable "kolmip_missions_enabled";
};

// Runs code on the server without suspension and returns the result to the client.
T_serverRun = {
    params ["_ticket", "_arguments", "_code", "_owner"];
    private _result = _arguments call _code;
    if (isNil "_result") then { _result = true };
    [_ticket, _result] remoteExecCall ["T_serverReply", _owner];
};
T_serverReply = {
    params ["_ticket", "_result"];
    T_replies set [_ticket, _result];
};

if (!hasInterface) exitWith {};

T_replies = createHashMap;
T_ticket = 0;
T_passed = 0;
T_failed = 0;
T_section = "";
T_shotIndex = 0;
T_camera = objNull;

T_log = { diag_log text format ["KOLMIP_TEST|%1", _this joinString "|"] };

T_onServer = {
    params ["_code", ["_arguments", []]];
    if (isServer) exitWith {
        private _result = true;
        isNil {
            private _value = _arguments call _code;
            if (!isNil "_value") then { _result = _value };
        };
        _result
    };
    T_ticket = T_ticket + 1;
    private _ticket = T_ticket;
    [_ticket, _arguments, _code, clientOwner] remoteExecCall ["T_serverRun", 2];
    private _limit = diag_tickTime + 20;
    waitUntil { uiSleep 0.05; _ticket in T_replies || {diag_tickTime > _limit} };
    if !(_ticket in T_replies) then { ["ERROR", T_section, "no answer from the server"] call T_log };
    T_replies getOrDefault [_ticket, false]
};

// Runs mod code on the client without suspension, like an event handler.
T_do = {
    params ["_code", ["_arguments", []]];
    isNil { _arguments call _code; true };
};

T_check = {
    params ["_name", ["_condition", false], ["_detail", ""]];
    if !(_condition isEqualType true) then { _condition = false };
    if (_condition) then { T_passed = T_passed + 1 } else { T_failed = T_failed + 1 };
    [["FAIL", "PASS"] select _condition, T_section, _name, _detail] call T_log;
};

T_wait = {
    params ["_condition", ["_timeout", 10], ["_arguments", []]];
    private _limit = diag_tickTime + _timeout;
    private _done = false;
    waitUntil {
        uiSleep 0.1;
        _done = _arguments call _condition;
        _done || {diag_tickTime > _limit}
    };
    _done
};

// The script on the computer reads this line and photographs the game window.
T_shot = {
    params ["_name"];
    T_shotIndex = T_shotIndex + 1;
    uiSleep 1;
    ["SHOT", T_section, format ["%1%2_%3", ["", "0"] select (T_shotIndex < 10), T_shotIndex, _name]] call T_log;
    uiSleep 2.5;
};

T_view = {
    params ["_target", "_offset"];
    private _position = if (_target isEqualType objNull) then { getPosATL _target } else { _target };
    if (isNull T_camera) then {
        T_camera = "camera" camCreate (_position vectorAdd _offset);
        T_camera cameraEffect ["internal", "back"];
        showCinemaBorder false;
    };
    T_camera camSetPos (_position vectorAdd _offset);
    T_camera camSetTarget (_position vectorAdd [0, 0, 0.3]);
    T_camera camCommit 0;
};
T_viewEnd = {
    if (isNull T_camera) exitWith {};
    T_camera cameraEffect ["terminate", "back"];
    camDestroy T_camera;
    T_camera = objNull;
};

// A failed or stuck section must not stop the others.
T_run = {
    params ["_name", "_file", ["_timeout", 180]];
    T_section = _name;
    ["SECTION", _name] call T_log;
    private _handle = [] execVM format ["sections\%1.sqf", _file];
    private _limit = diag_tickTime + _timeout;
    waitUntil { uiSleep 0.25; scriptDone _handle || {diag_tickTime > _limit} };
    if (!scriptDone _handle) then {
        terminate _handle;
        ["section finished in time", false, format ["%1 s", _timeout]] call T_check;
    };
    T_section = _name;
    call T_viewEnd;
    while { dialog } do { closeDialog 0; uiSleep 0.2 };
};

// Creates a calm civilian with a known profile on the server.
T_civilian = {
    params ["_position", ["_profile", []], ["_danger", 0]];
    private _netId = [{
        params ["_position", "_profile", "_danger"];
        private _unit = (createGroup [civilian, true]) createUnit ["C_man_polo_1_F", _position, [], 0, "NONE"];
        _unit setPosATL _position;
        _unit disableAI "PATH";
        [_unit, _danger] call kolmip_database_fnc_setConfiguredPersonDanger;
        private _data = [_unit] call kolmip_interactions_fnc_getCivilianProfileServer;
        { _data set _x } forEach _profile;
        netId _unit
    }, [_position, _profile, _danger]] call T_onServer;
    if !(_netId isEqualType "") exitWith { objNull };
    [{ !isNull objectFromNetId (_this select 0) }, 5, [_netId]] call T_wait;
    objectFromNetId _netId
};

// Clicks an answer in the dialogue window.
T_choose = {
    params ["_choiceId"];
    private _index = (uiNamespace getVariable ["kolmip_dialogue_choices", []]) findIf { (_x select 0) isEqualTo _choiceId };
    if (_index == -1) exitWith {
        [format ["choice '%1' is offered", _choiceId], false, str ((uiNamespace getVariable ["kolmip_dialogue_choices", []]) apply { _x select 0 })] call T_check;
        false
    };
    private _button = (uiNamespace getVariable ["kolmip_dialogue_display", displayNull]) displayCtrl (78910 + _index);
    _button ctrlActivate true;
    uiSleep 0.8;
    true
};
T_hasChoice = {
    params ["_choiceId"];
    (uiNamespace getVariable ["kolmip_dialogue_choices", []]) findIf { (_x select 0) isEqualTo _choiceId } != -1
};
T_setGlobal = {
    params ["_name", "_value"];
    missionNamespace setVariable [_name, _value, true];
    uiSleep 0.3;
};
