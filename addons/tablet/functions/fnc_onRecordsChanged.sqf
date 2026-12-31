#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Handles database record changed events to refresh active tablet views.
 *
 * Arguments:
 * 0: Changes [[table name, record ID, action]] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["persons", "P_1001", "save"] call kolmip_tablet_fnc_onRecordChanged;
 *
 * Public: No
 */

params [["_changes", [], [[]]]];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};

private _refreshVehicles = false;
{
    _x params ["_tableName", "_recordId", "_action"];
    if (_tableName isEqualTo "vehicles") then {
        _refreshVehicles = true;
        if (_action isEqualTo "delete" && {_recordId isEqualTo GVAR(currentVehicleId)}) then {
            GVAR(currentVehicleId) = "";
            (_display displayCtrl IDC_TABLET_VEHICLE_EMPTY_NOTICE) ctrlShow (GVAR(currentTab) == 2);
        };
    };
    if (_tableName isEqualTo "persons" && {_recordId isEqualTo GVAR(currentRecordId)}) then {
        if (_action isEqualTo "delete") then {
            GVAR(currentRecord) = createHashMap;
            GVAR(currentRecordId) = "";
            (_display displayCtrl IDC_TABLET_RECORD_GROUP) ctrlShow false;
            (_display displayCtrl IDC_TABLET_RECORD_EMPTY_NOTICE) ctrlShow (GVAR(currentTab) in [0, 1]);
            [LLSTRING(Status_RecordDeleted), "warning"] call FUNC(setStatus);
        } else {
            if (GVAR(currentTab) in [0, 1]) then {
                call FUNC(refreshCurrentRecord);
            };
        };
    };
} forEach _changes;

// Traffic registration can change many vehicles at once, so the list refreshes at most every few seconds.
if (_refreshVehicles && {GVAR(currentTab) == 2} && {!(missionNamespace getVariable [QGVAR(vehicleRefreshQueued), false])}) then {
    GVAR(vehicleRefreshQueued) = true;
    [{
        GVAR(vehicleRefreshQueued) = false;
        if (GVAR(currentTab) == 2) then {
            [] call FUNC(searchVehicles);
        };
    }, [], 3] call CBA_fnc_waitAndExecute;
};
