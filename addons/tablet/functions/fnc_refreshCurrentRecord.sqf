#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Refreshes the currently displayed person record from the database.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmip_tablet_fnc_refreshCurrentRecord;
 *
 * Public: No
 */

if (GVAR(currentRecordId) isEqualTo "") exitWith {};

[format [LLSTRING(Status_Loading), GVAR(currentRecordId)], "loading"] call FUNC(setStatus);

[GVAR(currentRecordId), {
    params ["_record", "_args", "_found"];

    private _display = uiNamespace getVariable [QGVAR(display), displayNull];
    if (isNull _display) exitWith {};

    if (!_found || {count _record == 0}) exitWith {
        [LLSTRING(Status_RefreshFailed), "error"] call FUNC(setStatus);
    };

    if ((_record getOrDefault ["id", ""]) isNotEqualTo GVAR(currentRecordId)) exitWith {};

    // Notes being typed must survive a refresh caused by another officer.
    private _notesControl = (_display displayCtrl IDC_TABLET_RECORD_GROUP) controlsGroupCtrl IDC_TABLET_RECORD_NOTES;
    private _typedNotes = ctrlText _notesControl;
    private _notesEdited = _typedNotes isNotEqualTo (GVAR(currentRecord) getOrDefault ["notes", ""]);

    GVAR(currentRecord) = _record;
    [_record] call FUNC(updateRecordView);
    if (_notesEdited) then {
        _notesControl ctrlSetText _typedNotes;
    };
    [LLSTRING(Status_Refreshed), "success"] call FUNC(setStatus);
}] call EFUNC(database,getPerson);
