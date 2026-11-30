#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_REGISTER_PERSON;
if (isNull _display) exitWith {};
private _targetControl = _display displayCtrl IDC_ZEUS_PERSON_TARGET;
private _statusControl = _display displayCtrl IDC_ZEUS_PERSON_STATUS;
private _dangerControl = _display displayCtrl IDC_ZEUS_PERSON_DANGER;
private _dispatcherControl = _display displayCtrl IDC_ZEUS_PERSON_DISPATCHER;
private _emsControl = _display displayCtrl IDC_ZEUS_PERSON_EMS;
private _registerVehicleControl = _display displayCtrl IDC_ZEUS_PERSON_REGISTER_VEHICLE;
private _target = objectFromNetId (_targetControl lbData (lbCurSel _targetControl));
if (isNull _target) exitWith {TRACE_1("Zeus person form has no valid selected target: row=%1",lbCurSel _targetControl);};
private _data = createHashMapFromArray [
    ["target", netId _target],
    ["status", parseNumber (_statusControl lbData (lbCurSel _statusControl))],
    ["danger", parseNumber (_dangerControl lbData (lbCurSel _dangerControl))],
    ["isDispatcher", (_dispatcherControl lbData (lbCurSel _dispatcherControl)) isEqualTo "1"],
    ["isEMS", (_emsControl lbData (lbCurSel _emsControl)) isEqualTo "1"],
    ["registerVehicle", (_registerVehicleControl lbData (lbCurSel _registerVehicleControl)) isEqualTo "1"],
    ["wantedReason", ctrlText (_display displayCtrl IDC_ZEUS_PERSON_WANTED_REASON)]
];
TRACE_2("Submitting Zeus person registration: target=%1 data=%2",_target,_data);
[QGVAR(zeusRegistrationRequest), [clientOwner, player, "person", _data]] call CBA_fnc_serverEvent;
closeDialog 0;
