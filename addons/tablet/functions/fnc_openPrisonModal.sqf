#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Opens the prison confirmation modal and displays every registered charge.
 *
 * Public: No
 */

if (GVAR(currentRecordId) isEqualTo "" || {count GVAR(currentRecord) == 0}) exitWith {};
if !([player] call EFUNC(common,isPolice)) exitWith {};

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};

private _record = GVAR(currentRecord);
if (
    _record getOrDefault ["isImprisoned", false]
    || {_record getOrDefault ["isPolice", false]}
    || {_record getOrDefault ["isEMS", false]}
    || {_record getOrDefault ["isDispatcher", false]}
) exitWith {};

GVAR(prisonTargetRecordId) = GVAR(currentRecordId);
private _name = _record getOrDefault ["fullName", "Unknown"];
(_display displayCtrl IDC_TABLET_MODAL_PRISON_QUESTION) ctrlSetText format [
    LLSTRING(Prison_ConfirmText),
    _name
];

private _chargesControl = _display displayCtrl IDC_TABLET_MODAL_PRISON_CHARGES;
lbClear _chargesControl;
private _crimes = _record getOrDefault ["criminalRecord", []];
if (_crimes isEqualTo []) then {
    _chargesControl lbAdd LLSTRING(Prison_NoCharges);
} else {
    {
        private _crime = _x;
        private _title = _crime getOrDefault ["title", "Unknown offense"];
        private _severity = _crime getOrDefault ["severity", 1];
        private _date = _crime getOrDefault ["date", "N/A"];
        private _notes = _crime getOrDefault ["notes", ""];
        private _chargeText = if (_notes isEqualTo "") then {
            format ["[%1] (Level %2) %3", _date, _severity, _title]
        } else {
            format ["[%1] (Level %2) %3 - %4", _date, _severity, _title, _notes]
        };
        _chargesControl lbAdd _chargeText;
    } forEach _crimes;
};

(_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow false;
(_display displayCtrl IDC_TABLET_MODAL_PRISON_BG) ctrlShow true;
(_display displayCtrl IDC_TABLET_MODAL_PRISON_GROUP) ctrlShow true;
