#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Toggles license status (driving or gun) for the currently selected person.
 *
 * Arguments:
 * 0: License toggle control ID <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [IDC_TABLET_BTN_TOGGLE_DRIVE] call kolmip_tablet_fnc_toggleLicense;
 *
 * Public: No
 */

params [["_controlIdc", -1, [0]]];

private _licKey = switch (_controlIdc) do {
    case IDC_TABLET_BTN_TOGGLE_DRIVE: { "drivingLicense" };
    case IDC_TABLET_BTN_TOGGLE_GUN: { "gunLicense" };
    default { "" };
};
if (_licKey isEqualTo "") exitWith {};

if (GVAR(currentRecordId) isEqualTo "" || {count GVAR(currentRecord) == 0}) exitWith {};
if (GVAR(isSaving)) exitWith {};

private _currentVal = GVAR(currentRecord) getOrDefault [_licKey, false];
private _newVal = !_currentVal;
GVAR(currentRecord) set [_licKey, _newVal];

GVAR(isSaving) = true;
[LLSTRING(Status_Saving), "loading"] call FUNC(setStatus);

// Update view optimistically
[GVAR(currentRecord)] call FUNC(updateRecordView);

["persons", GVAR(currentRecordId), createHashMapFromArray [[_licKey, _newVal]], {
    params ["_res", "_args", "_success"];
    _args params ["_key"];

    GVAR(isSaving) = false;

    if (!_success) exitWith {
        [LLSTRING(Status_LicenseFailed), "error"] call FUNC(setStatus);
        call FUNC(refreshCurrentRecord);
    };

    [LLSTRING(Status_Saved), "success"] call FUNC(setStatus);
}, [_licKey]] call EFUNC(database,patchRecord);
