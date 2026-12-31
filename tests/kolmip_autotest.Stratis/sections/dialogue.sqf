private _start = {
    params ["_unit"];
    [{ [_this select 0] call kolmip_dialogue_fnc_requestStart }, [_unit]] call T_do;
    [{ kolmip_dialogue_sessionId >= 0 && {dialog} }, 8] call T_wait
};
private _near = { (getPosATL player) getPos [2.5, getDir player] };
if (!isNil "T_wantedUnit") then { [{ deleteVehicle (_this select 0) }, [T_wantedUnit]] call T_onServer };
player setPosATL T_base;
["kolmip_dialogue_escapeChance", 0] call T_setGlobal;

// 1. Cooperative person with nothing to hide
private _unit = [call _near, [["category", "clean"], ["compliance", 300], ["stress", 60], ["isWanted", false]]] call T_civilian;
["officer can talk to the person", [player, _unit] call kolmip_dialogue_fnc_canTalk] call T_check;
["dialogue window opens", [_unit] call _start] call T_check;
["dialog_powitanie"] call T_shot;
["person stops", _unit getVariable ["kolmip_interactions_stoppedForPolice", false]] call T_check;
["name is hidden before the ID is shown", (ctrlText ((uiNamespace getVariable ["kolmip_dialogue_display", displayNull]) displayCtrl 78901)) isEqualTo localize "STR_KOLMIP_Dialogue_Speaker_Unknown"] call T_check;
{ [_x] call T_choose } forEach ["explain", "witness", "calm", "id"];
["check is offered after the ID", ["check"] call T_hasChoice] call T_check;
["dialog_dokument"] call T_shot;
["check"] call T_choose;
["dialog_sprawdzenie"] call T_shot;
private _historyCount = count kolmip_dialogue_history;
private _state = [{ ((_this select 0) getVariable "kolmip_dialogue_session") get "state" }, [_unit]] call T_onServer;
["radio_id"] call T_choose;
["radio check closes the window", [{ !dialog }, 3] call T_wait] call T_check;
["dialog_radio"] call T_shot;
["conversation opens again after the radio check", [_unit] call _start] call T_check;
["conversation continues in the same place", count kolmip_dialogue_history == _historyCount
    && {!(["id"] call T_hasChoice)} && {!(["explain"] call T_hasChoice)}
    && {_state isEqualTo ([{ ((_this select 0) getVariable "kolmip_dialogue_session") get "state" }, [_unit]] call T_onServer)}] call T_check;
["check"] call T_choose;
player addItem "kolmip_tablet_policeTablet";
["tablet"] call T_choose;
["tablet opens from the conversation", [{ !isNull (uiNamespace getVariable ["kolmip_tablet_display", displayNull]) }, 5] call T_wait] call T_check;
["dialog_tablet"] call T_shot;
closeDialog 0;
uiSleep 0.5;
["conversation opens again after the tablet", [_unit] call _start] call T_check;
["dialog_powrot"] call T_shot;
["search"] call T_choose;
["apology is offered after an empty search", ["apologise"] call T_hasChoice] call T_check;
["apologise"] call T_choose;
["penalty"] call T_choose;
["dialog_mandat"] call T_shot;
["penalty_speeding"] call T_choose;
["dialog_historia"] call T_shot;
["ticket is saved in the record", [{
    params ["_unit"];
    count ((["persons", _unit getVariable ["kolmip_database_personId", ""]] call kolmip_database_fnc_getRecordServer) getOrDefault ["criminalRecord", []]) == 1
}, [_unit]] call T_onServer] call T_check;
["release"] call T_choose;
["window closes after the release", [{ !dialog }, 5] call T_wait] call T_check;
private _trust = [{ kolmip_dialogue_trust }] call T_onServer;
["trust is calculated", _trust isEqualType 0 && {_trust != 50}, str _trust] call T_check;
[{ deleteVehicle (_this select 0) }, [_unit]] call T_onServer;

// 2. Person who refuses
_unit = [call _near, [["category", "clean"], ["compliance", -300], ["stress", 0], ["isWanted", false]]] call T_civilian;
[_unit] call _start;
["id"] call T_choose;
["refused ID can be insisted on", ["insist_id"] call T_hasChoice] call T_check;
["dialog_odmowa"] call T_shot;
closeDialog 0;
["session ends when the window is closed", [{ [{ count kolmip_dialogue_sessions == 0 }] call T_onServer }, 5] call T_wait] call T_check;
[{ deleteVehicle (_this select 0) }, [_unit]] call T_onServer;

// 3. Wanted person surrenders
_unit = [call _near, [["compliance", 300], ["stress", 0]]] call T_civilian;
[{ [_this select 0, 2, "Test"] call kolmip_database_fnc_registerConfiguredPerson }, [_unit]] call T_onServer;
[_unit] call _start;
["id"] call T_choose;
["window does not show the warrant", (kolmip_dialogue_history joinString " ") find "Test" == -1] call T_check;
["check"] call T_choose;
["wanted"] call T_choose;
["dialog_poszukiwany"] call T_shot;
[{
    private _profile = [_this select 0] call kolmip_interactions_fnc_getCivilianProfileServer;
    _profile set ["stress", 0];
}, [_unit]] call T_onServer;
["arrest"] call T_choose;
["person surrenders", [{ (_this select 0) getVariable ["kolmip_interactions_surrenderedForPolice", false] }, 8, [_unit]] call T_wait] call T_check;
["dialog_aresztowanie"] call T_shot;
[{ deleteVehicle (_this select 0) }, [_unit]] call T_onServer;

// 4. Guilty person runs away
["kolmip_dialogue_escapeChance", 100] call T_setGlobal;
_unit = [call _near, [["category", "unregistered"], ["compliance", -300], ["stress", 0], ["dangerous", 6]], 0] call T_civilian;
[{ (_this select 0) setVariable ["kolmip_interactions_stoppedForPolice", true, true] }, [_unit]] call T_onServer;
[_unit] call _start;
["id"] call T_choose;
["insist_id"] call T_choose;
["guilty person runs away", [{ (_this select 0) getVariable ["kolmip_interactions_escapeActive", false] }, 8, [_unit]] call T_wait] call T_check;
["dialog_ucieczka"] call T_shot;
["window closes when the person runs", !dialog] call T_check;
[{ deleteVehicle (_this select 0) }, [_unit]] call T_onServer;
["kolmip_dialogue_escapeChance", 1] call T_setGlobal;

// 5. Vehicle crew
private _pair = [{
    params ["_position"];
    private _car = createVehicle ["C_Hatchback_01_F", _position, [], 0, "NONE"];
    private _driver = (createGroup [civilian, true]) createUnit ["C_man_1", _position, [], 5, "NONE"];
    _driver moveInDriver _car;
    [_driver, 0] call kolmip_database_fnc_setConfiguredPersonDanger;
    [netId _car, netId _driver]
}, [(getPosATL player) getPos [4, getDir player]]] call T_onServer;
uiSleep 1;
private _driver = objectFromNetId (_pair select 1);
["driver can be talked to", [_driver] call _start] call T_check;
["dialog_kierowca"] call T_shot;
closeDialog 0;
[{ { deleteVehicle objectFromNetId _x } forEach [_this select 1, _this select 0] }, _pair] call T_onServer;
