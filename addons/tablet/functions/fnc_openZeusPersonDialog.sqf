#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_REGISTER_PERSON;
if (isNull _display) exitWith {};
private _targets = _display displayCtrl IDC_ZEUS_PERSON_TARGET;
{
    if (!isNull _x) then {
        private _row = _targets lbAdd format ["%1 (%2) — %3", name _x, typeOf _x, mapGridPosition (getPosATL _x)];
        _targets lbSetData [_row, netId _x];
    };
} forEach (uiNamespace getVariable [QGVAR(zeusPersonCandidates), []]);
if (lbSize _targets == 0) then {_targets lbAdd (localize LSTRING(Zeus_NoPersonNearby))};
if (lbSize _targets > 0) then {_targets lbSetCurSel 0};

private _status = _display displayCtrl IDC_ZEUS_PERSON_STATUS;
{
    _x params ["_label", "_value"];
    private _row = _status lbAdd (localize _label);
    _status lbSetData [_row, _value];
} forEach [
    [LSTRING(Eden_PersonStatus_NotConfigured), "0"],
    [LSTRING(Eden_PersonStatus_Innocent), "1"],
    [LSTRING(Eden_PersonStatus_Wanted), "2"],
    [LSTRING(Eden_PersonStatus_Police), "3"],
    [LSTRING(Eden_PersonStatus_EMS), "4"]
];
_status lbSetCurSel 0;

private _danger = _display displayCtrl IDC_ZEUS_PERSON_DANGER;
private _automatic = _danger lbAdd (localize LSTRING(Eden_DangerLevel_Automatic));
_danger lbSetData [_automatic, "-1"];
for "_level" from 0 to 10 do {
    private _row = _danger lbAdd str _level;
    _danger lbSetData [_row, str _level];
};
_danger lbSetCurSel 0;

{
    private _ctrl = _display displayCtrl (_x select 0);
    private _noRow = _ctrl lbAdd (localize LSTRING(Zeus_No));
    _ctrl lbSetData [_noRow, "0"];
    private _yesRow = _ctrl lbAdd (localize LSTRING(Zeus_Yes));
    _ctrl lbSetData [_yesRow, "1"];
    _ctrl lbSetCurSel (_x select 1);
} forEach [
    [IDC_ZEUS_PERSON_DISPATCHER, 0],
    [IDC_ZEUS_PERSON_EMS, 0],
    [IDC_ZEUS_PERSON_REGISTER_VEHICLE, 1]
];
