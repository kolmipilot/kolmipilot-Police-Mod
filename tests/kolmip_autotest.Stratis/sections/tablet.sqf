#include "\z\kolmip\addons\tablet\UI\defineRes.hpp"
private _vehicleId = [{
    params ["_position", "_ownerId"];
    T_car = createVehicle ["C_Offroad_01_F", _position, [], 0, "NONE"];
    ([T_car, "TEST-01", _ownerId, true, "Test"] call kolmip_database_fnc_registerVehicleServer) select 1
}, [T_base getPos [15, T_heading + 90], missionNamespace getVariable ["T_wantedPerson", ""]]] call T_onServer;
["vehicle is registered", _vehicleId isEqualType "" && {_vehicleId isNotEqualTo ""}, str _vehicleId] call T_check;

[{ [player] call kolmip_tablet_fnc_openTablet }] call T_do;
["tablet opens", [{ !isNull (uiNamespace getVariable ["kolmip_tablet_display", displayNull]) }, 5] call T_wait] call T_check;
disableSerialization;
private _display = uiNamespace getVariable ["kolmip_tablet_display", displayNull];
private _list = _display displayCtrl IDC_TABLET_LIST_PERSONS;
["person list is filled", [{ lbSize ((uiNamespace getVariable "kolmip_tablet_display") displayCtrl IDC_TABLET_LIST_PERSONS) > 0 }, 10] call T_wait] call T_check;
["tablet_osoby"] call T_shot;

private _index = -1;
for "_i" from 0 to (lbSize _list - 1) do { if ((_list lbData _i) isEqualTo (missionNamespace getVariable ["T_wantedPerson", ""])) then { _index = _i } };
_list lbSetCurSel _index;
["person record opens", [{ kolmip_tablet_currentRecordId isEqualTo (missionNamespace getVariable ["T_wantedPerson", "-"]) }, 10] call T_wait] call T_check;
["tablet_kartoteka"] call T_shot;

{
    _x params ["_open", "_close", "_name"];
    [{ call (missionNamespace getVariable (_this select 0)) }, [_open]] call T_do;
    [_name] call T_shot;
    [{ call (missionNamespace getVariable (_this select 0)) }, [_close]] call T_do;
} forEach [
    ["kolmip_tablet_fnc_openCrimeModal", "kolmip_tablet_fnc_closeCrimeModal", "tablet_zarzut"],
    ["kolmip_tablet_fnc_openWantedModal", "kolmip_tablet_fnc_closeWantedModal", "tablet_poszukiwanie"],
    ["kolmip_tablet_fnc_openPrisonModal", "kolmip_tablet_fnc_closePrisonModal", "tablet_wyrok"]
];

[{ [1] call kolmip_tablet_fnc_setTab }] call T_do;
["wanted list contains the wanted person", [{
    private _list = (uiNamespace getVariable "kolmip_tablet_display") displayCtrl IDC_TABLET_LIST_PERSONS;
    private _ids = [];
    for "_i" from 0 to (lbSize _list - 1) do { _ids pushBack (_list lbData _i) };
    (missionNamespace getVariable ["T_wantedPerson", "-"]) in _ids
}, 8] call T_wait] call T_check;
["tablet_poszukiwani"] call T_shot;
[{ [2] call kolmip_tablet_fnc_setTab }] call T_do;
[{ (((uiNamespace getVariable "kolmip_tablet_display") displayCtrl IDC_TABLET_LIST_PERSONS) lbData 0) isNotEqualTo "" }, 10] call T_wait;
uiSleep 1;
_list lbSetCurSel 0;
["vehicle record opens", [{ kolmip_tablet_currentVehicleId isNotEqualTo "" }, 10] call T_wait] call T_check;
["tablet_pojazdy"] call T_shot;
[{ [3] call kolmip_tablet_fnc_setTab }] call T_do;
["tablet_dyspozytornia"] call T_shot;
closeDialog 0;
["tablet closes", [{ isNull (uiNamespace getVariable ["kolmip_tablet_display", displayNull]) }, 5] call T_wait] call T_check;
[{ deleteVehicle T_car }] call T_onServer;
