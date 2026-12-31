#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Searches registered vehicles and populates the shared result list.
 *
 * Arguments:
 * 0: Number of already loaded rows <NUMBER> (Default: 0)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_offset", 0, [0]]];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};
if !([player] call EFUNC(common,isPolice)) exitWith {};

private _criteria = createHashMap;
private _searchText = ctrlText (_display displayCtrl IDC_TABLET_SEARCH_INPUT);
if (_searchText isNotEqualTo "") then {
    _criteria set ["search", _searchText];
};

[
    _criteria,
    GVAR(currentVehicleId),
    GVAR(currentTab),
    true,
    {
        params ["_records", "_previousId", "_success", "_offset"];
        private _display = uiNamespace getVariable [QGVAR(display), displayNull];
        if (isNull _display || GVAR(currentTab) == 3) exitWith {};

        (_display displayCtrl IDC_TABLET_BTN_SEARCH) ctrlEnable true;
        private _list = _display displayCtrl IDC_TABLET_LIST_PERSONS;
        private _countControl = _display displayCtrl IDC_TABLET_RESULTS_COUNT;
        if (_offset == 0) then {
            lbClear _list;
        } else {
            // The last row is the "load more" entry.
            _list lbDelete (lbSize _list - 1);
        };

        if (!_success) exitWith {
            [LLSTRING(Status_Error), "error"] call FUNC(setStatus);
            _countControl ctrlSetText LLSTRING(Search_Failed);
            _countControl ctrlSetTextColor [1, 0.3, 0.3, 1];
        };

        private _selectedIndex = -1;
        {
            private _vehicle = _x;
            private _vehicleId = _vehicle getOrDefault ["vehicleId", ""];
            private _plate = _vehicle getOrDefault ["plate", LLSTRING(Unknown)];
            private _name = _vehicle getOrDefault ["displayName", _vehicle getOrDefault ["className", "Vehicle"]];
            private _owner = _vehicle getOrDefault ["ownerName", ""];
            private _isWanted = _vehicle getOrDefault ["isWanted", false];
            private _vType = _vehicle getOrDefault ["vehicleType", "civilian"];
            private _isPolice = _vehicle getOrDefault ["isPolice", _vType isEqualTo "police"];
            private _isEMS = _vehicle getOrDefault ["isEMS", _vType isEqualTo "ems"];

            private _typePrefix = switch (true) do {
                case _isWanted: { LLSTRING(Prefix_Wanted) + " " };
                case (_vehicle getOrDefault ["isTowed", false]): { LLSTRING(Prefix_Towed) + " " };
                case _isPolice: { LLSTRING(Prefix_Police) + " " };
                case _isEMS: { "[EMS] " };
                default { "" };
            };
            private _entry = format ["%1%2 | %3", _typePrefix, _plate, _name];
            if (_owner isNotEqualTo "") then {
                _entry = format ["%1 (%2)", _entry, _owner];
            };

            private _index = _list lbAdd _entry;
            _list lbSetData [_index, _vehicleId];
            private _color = switch (true) do {
                case _isWanted: { [1, 0.35, 0.35, 1] };
                case _isPolice: { [0.45, 0.75, 1.0, 1] };
                case _isEMS: { [1.0, 0.75, 0.3, 1] };
                default { [0.9, 0.9, 0.9, 1] };
            };
            _list lbSetColor [_index, _color];
            if (_vehicleId isEqualTo _previousId) then {
                _selectedIndex = _index;
            };
        } forEach _records;

        _countControl ctrlSetTextColor [0.7, 0.8, 0.9, 1];
        _countControl ctrlSetText format [LLSTRING(Search_Count), _offset + count _records];
        if (_offset + count _records == 0) then {
            [LLSTRING(Status_Empty), "warning"] call FUNC(setStatus);
            GVAR(currentVehicleId) = "";
            (_display displayCtrl IDC_TABLET_VEHICLE_EMPTY_NOTICE) ctrlShow true;
            (_display displayCtrl IDC_TABLET_VEHICLE_NAME) ctrlSetText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_PLATE) ctrlSetText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_OWNER) ctrlSetText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_CLASS) ctrlSetText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_STATUS) ctrlSetText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_WANTED_REASON) ctrlSetStructuredText parseText "";
            (_display displayCtrl IDC_TABLET_VEHICLE_NOTES) ctrlSetStructuredText parseText "";
        } else {
            [format [LLSTRING(Status_QueryDone), count _records], "success"] call FUNC(setStatus);
            if (_selectedIndex < 0 && _offset == 0) then {
                _selectedIndex = 0;
            };
            if (_selectedIndex >= 0) then {
                _list lbSetCurSel _selectedIndex;
            };
        };
    },
    _offset
] call FUNC(startSearch);
