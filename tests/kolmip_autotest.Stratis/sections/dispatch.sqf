#include "\z\kolmip\addons\tablet\UI\defineRes.hpp"
disableSerialization;
player setPosATL T_base;
[{ [player] call kolmip_tablet_fnc_openTablet; [3] call kolmip_tablet_fnc_setTab; call kolmip_tablet_fnc_openDispatchCreateModal }] call T_do;
private _display = uiNamespace getVariable ["kolmip_tablet_display", displayNull];
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_TITLE) ctrlSetText "Test zgloszenia";
(_display displayCtrl IDC_TABLET_MODAL_DISPATCH_DESC) ctrlSetText "Opis testowy";
["dyspozytornia_nowe"] call T_shot;
[{ call kolmip_tablet_fnc_createDispatchIncident; call kolmip_tablet_fnc_closeDispatchCreateModal }] call T_do;
["incident reaches the client", [{ kolmip_tablet_dispatchIncidents findIf { (_x getOrDefault ["title", ""]) isEqualTo "Test zgloszenia" } != -1 }, 10] call T_wait] call T_check;
private _index = kolmip_tablet_dispatchIncidents findIf { (_x getOrDefault ["title", ""]) isEqualTo "Test zgloszenia" };
if (_index == -1) exitWith {};
private _incidentId = (kolmip_tablet_dispatchIncidents select _index) get "id";
kolmip_tablet_selectedDispatchIncident = _incidentId;
[{ call kolmip_tablet_fnc_joinDispatchIncident }] call T_do;
["officer joins and the incident is in progress", [{
    ([{ (["incidents", _this select 0] call kolmip_database_fnc_getRecordServer) getOrDefault ["status", ""] }, _this] call T_onServer) isEqualTo "In Progress"
}, 8, [_incidentId]] call T_wait] call T_check;
["dyspozytornia_w_toku"] call T_shot;
kolmip_tablet_selectedDispatchIncident = _incidentId;
(_display displayCtrl IDC_TABLET_DISPATCH_REASON) ctrlSetText "Zakonczone";
(_display displayCtrl IDC_TABLET_DISPATCH_NOTE) ctrlSetText "Test";
[{ call kolmip_tablet_fnc_completeDispatchIncident }] call T_do;
["incident is completed", [{
    ([{ (["incidents", _this select 0] call kolmip_database_fnc_getRecordServer) getOrDefault ["status", ""] }, _this] call T_onServer) isEqualTo "Completed"
}, 8, [_incidentId]] call T_wait] call T_check;
["dyspozytornia_zakonczone"] call T_shot;
