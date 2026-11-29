#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Searches persons asynchronously in the database based on UI criteria.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};

if (GVAR(currentTab) == 2) exitWith {
    call FUNC(searchVehicles);
};
if !([player] call EFUNC(common,isPolice)) exitWith {};

private _criteria = createHashMap;
private _queryText = ctrlText (_display displayCtrl IDC_TABLET_SEARCH_INPUT);
if (_queryText isNotEqualTo "") then {
    _criteria set ["search", _queryText];
};
if (GVAR(filterWantedOnly) || {GVAR(currentTab) == 1}) then {
    _criteria set ["isWanted", true];
};

[
    _criteria,
    GVAR(currentRecordId),
    GVAR(currentTab),
    false,
    {
        params ["_results", "_previousId", "_success"];
        private _display = uiNamespace getVariable [QGVAR(display), displayNull];
        if (isNull _display || {GVAR(currentTab) == 3}) exitWith {};

        (_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlEnable true;
        if (!_success) exitWith {
            [LLSTRING(Status_Error), "error"] call FUNC(setStatus);
            private _ctrlCount = _display displayCtrl IDC_TABLET_RESULTS_COUNT;
            _ctrlCount ctrlSetText "Search failed";
            _ctrlCount ctrlSetTextColor [1, 0.3, 0.3, 1];
        };

        private _ctrlList = _display displayCtrl IDC_TABLET_LIST_PERSONS;
        lbClear _ctrlList;
        private _selectedIndex = -1;

        {
            private _rec = _x;
            private _id = _rec getOrDefault ["id", ""];
            private _fullName = _rec getOrDefault ["fullName", "Unknown"];
            private _isWanted = _rec getOrDefault ["isWanted", false];
            private _isPolice = _rec getOrDefault ["isPolice", false];
            private _isEMS = _rec getOrDefault ["isEMS", false];

            private _tag = switch (true) do {
                case _isWanted: { "[!] " };
                case _isPolice: { "[POLICE] " };
                case _isEMS: { "[EMS] " };
                default { "" };
            };
            private _index = _ctrlList lbAdd format ["%1%2 (%3)", _tag, _fullName, _id];
            _ctrlList lbSetData [_index, _id];

            private _color = switch (true) do {
                case _isWanted: { [1.0, 0.35, 0.35, 1] };
                case _isPolice: { [0.45, 0.75, 1.0, 1] };
                case _isEMS: { [1.0, 0.75, 0.3, 1] };
                default { [0.90, 0.90, 0.90, 1] };
            };
            _ctrlList lbSetColor [_index, _color];
            if (_id isEqualTo _previousId) then {
                _selectedIndex = _index;
            };
        } forEach _results;

        private _count = count _results;
        private _ctrlCount = _display displayCtrl IDC_TABLET_RESULTS_COUNT;
        _ctrlCount ctrlSetTextColor [0.7, 0.8, 0.9, 1];
        if (_count == 0) then {
            _ctrlCount ctrlSetText "0 records found";
            [LLSTRING(Status_Empty), "warning"] call FUNC(setStatus);
        } else {
            _ctrlCount ctrlSetText format ["%1 records found", _count];
            [format ["Query returned %1 records", _count], "success"] call FUNC(setStatus);
        };
        if (_selectedIndex != -1) then {
            _ctrlList lbSetCurSel _selectedIndex;
        };
    }
] call FUNC(startSearch);
