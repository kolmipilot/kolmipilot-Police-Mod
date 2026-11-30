#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_REGISTER_VEHICLE;
if (isNull _display) exitWith {};
private _vehicleControl = _display displayCtrl IDC_ZEUS_VEHICLE_TARGET;
{
    if (!isNull _x) then {
        private _vehicleName = getText (configOf _x >> "displayName");
        private _row = _vehicleControl lbAdd format ["%1 (%2)", _vehicleName, mapGridPosition (getPosATL _x)];
        _vehicleControl lbSetData [_row, netId _x];
    };
} forEach (uiNamespace getVariable [QGVAR(zeusVehicleCandidates), []]);
if (lbSize _vehicleControl == 0) then {_vehicleControl lbAdd (localize LSTRING(Zeus_NoVehicleNearby))};
if (lbSize _vehicleControl > 0) then {_vehicleControl lbSetCurSel 0};

call FUNC(updateZeusVehicleOwners);

private _typeControl = _display displayCtrl IDC_ZEUS_VEHICLE_TYPE;
{
    _x params ["_key", "_value"];
    private _row = _typeControl lbAdd (localize _key);
    _typeControl lbSetData [_row, _value];
} forEach [
    [LSTRING(VehicleType_Civilian), "0"],
    [LSTRING(VehicleType_Police), "1"],
    [LSTRING(VehicleType_EMS), "2"]
];
_typeControl lbSetCurSel 0;

private _wantedControl = _display displayCtrl IDC_ZEUS_VEHICLE_WANTED;
private _noRow = _wantedControl lbAdd (localize LSTRING(Zeus_No));
_wantedControl lbSetData [_noRow, "0"];
private _yesRow = _wantedControl lbAdd (localize LSTRING(Zeus_Yes));
_wantedControl lbSetData [_yesRow, "1"];
_wantedControl lbSetCurSel 0;
(_display displayCtrl IDC_ZEUS_VEHICLE_PLATE) ctrlSetText "";
(_display displayCtrl IDC_ZEUS_VEHICLE_REASON) ctrlSetText "";
(_display displayCtrl IDC_ZEUS_VEHICLE_NOTES) ctrlSetText "";
