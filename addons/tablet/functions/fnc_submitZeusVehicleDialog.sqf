#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_REGISTER_VEHICLE;
if (isNull _display) exitWith {};
private _targetControl = _display displayCtrl IDC_ZEUS_VEHICLE_TARGET;
private _ownerControl = _display displayCtrl IDC_ZEUS_VEHICLE_OWNER;
private _typeControl = _display displayCtrl IDC_ZEUS_VEHICLE_TYPE;
private _wantedControl = _display displayCtrl IDC_ZEUS_VEHICLE_WANTED;
private _target = objectFromNetId (_targetControl lbData (lbCurSel _targetControl));
if (isNull _target) exitWith {TRACE_1("Zeus vehicle form has no valid selected target: row=%1",lbCurSel _targetControl);};
private _plate = ctrlText (_display displayCtrl IDC_ZEUS_VEHICLE_PLATE);
if (_plate isEqualTo "") then {
    _plate = getPlateNumber _target;
    TRACE_2("Read Arma license plate from Zeus vehicle: vehicle=%1 plate=%2",_target,_plate);
};
if (_plate isEqualTo "") exitWith {
    TRACE_1("No Arma license plate is configured for Zeus-selected vehicle %1",_target);
};
private _data = createHashMapFromArray [
    ["target", netId _target],
    ["owner", _ownerControl lbData (lbCurSel _ownerControl)],
    ["plate", _plate],
    ["type", parseNumber (_typeControl lbData (lbCurSel _typeControl))],
    ["isWanted", (_wantedControl lbData (lbCurSel _wantedControl)) isEqualTo "1"],
    ["wantedReason", ctrlText (_display displayCtrl IDC_ZEUS_VEHICLE_REASON)],
    ["notes", ctrlText (_display displayCtrl IDC_ZEUS_VEHICLE_NOTES)]
];
TRACE_2("Submitting Zeus vehicle registration: target=%1 data=%2",_target,_data);
[QGVAR(zeusRegistrationRequest), [clientOwner, player, "vehicle", _data]] call CBA_fnc_serverEvent;
closeDialog 0;
