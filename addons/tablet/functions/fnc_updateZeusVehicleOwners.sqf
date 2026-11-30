#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_REGISTER_VEHICLE;
if (isNull _display) exitWith {};
private _vehicleControl = _display displayCtrl IDC_ZEUS_VEHICLE_TARGET;
private _ownerControl = _display displayCtrl IDC_ZEUS_VEHICLE_OWNER;
lbClear _ownerControl;
private _none = _ownerControl lbAdd (localize LSTRING(Zeus_NoOwner));
_ownerControl lbSetData [_none, ""];
private _vehicle = objectFromNetId (_vehicleControl lbData (lbCurSel _vehicleControl));
if (!isNull _vehicle) then {
    {
        if (!isNull _x) then {
            private _row = _ownerControl lbAdd format ["%1 (%2)", name _x, typeOf _x];
            _ownerControl lbSetData [_row, netId _x];
        };
    } forEach crew _vehicle;
};
_ownerControl lbSetCurSel 0;
