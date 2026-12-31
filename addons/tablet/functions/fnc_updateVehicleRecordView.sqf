#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Displays a vehicle's registration, owner and wanted status.
 *
 * Arguments:
 * 0: Vehicle record <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_record", createHashMap, [createHashMap]]];
private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display || {count _record == 0}) exitWith {};

(_display displayCtrl IDC_TABLET_VEHICLE_EMPTY_NOTICE) ctrlShow false;
(_display displayCtrl IDC_TABLET_VEHICLE_NAME) ctrlSetText (_record getOrDefault ["displayName", _record getOrDefault ["className", "Vehicle"]]);
(_display displayCtrl IDC_TABLET_VEHICLE_PLATE) ctrlSetText format ["%1: %2", LLSTRING(Vehicle_Plate), _record getOrDefault ["plate", ""]];
private _ownerName = _record getOrDefault ["ownerName", ""];
if (_ownerName isEqualTo "") then {
    _ownerName = LLSTRING(Vehicle_NoOwner);
};
(_display displayCtrl IDC_TABLET_VEHICLE_OWNER) ctrlSetText format ["%1: %2", LLSTRING(Vehicle_Owner), _ownerName];
private _vType = _record getOrDefault ["vehicleType", "civilian"];
private _typeBadge = switch (_vType) do {
    case "police": { " " + LLSTRING(Prefix_Police) };
    case "ems": { " [EMS]" };
    default { "" };
};
(_display displayCtrl IDC_TABLET_VEHICLE_CLASS) ctrlSetText format ["%1: %2%3", LLSTRING(Vehicle_Class), _record getOrDefault ["className", ""], _typeBadge];

private _isWanted = _record getOrDefault ["isWanted", false];
private _isPolice = _record getOrDefault ["isPolice", _vType isEqualTo "police"];
private _isEMS = _record getOrDefault ["isEMS", _vType isEqualTo "ems"];

private _status = switch (true) do {
    case _isWanted: { LLSTRING(Vehicle_Wanted) };
    case (_record getOrDefault ["isTowed", false]): { LLSTRING(Vehicle_Towed) };
    case _isPolice: { LLSTRING(Vehicle_PoliceVehicle) };
    case _isEMS: { LLSTRING(Vehicle_EMSVehicle) };
    default { LLSTRING(Vehicle_Registered) };
};
private _statusControl = _display displayCtrl IDC_TABLET_VEHICLE_STATUS;
_statusControl ctrlSetText format ["%1: %2", LLSTRING(Vehicle_Status), _status];
private _statusColor = switch (true) do {
    case _isWanted: { [1, 0.35, 0.35, 1] };
    case _isPolice: { [0.35, 0.65, 1.0, 1] };
    case _isEMS: { [1.0, 0.75, 0.3, 1] };
    default { [0.45, 0.85, 0.55, 1] };
};
_statusControl ctrlSetTextColor _statusColor;

private _reason = _record getOrDefault ["wantedReason", ""];
(_display displayCtrl IDC_TABLET_VEHICLE_WANTED_REASON) ctrlSetStructuredText parseText (
    if (_reason isEqualTo "") then { "" } else { format ["<t color='#e07070'>%1: %2</t>", LLSTRING(Vehicle_WantedReason), _reason] }
);
private _notes = _record getOrDefault ["notes", ""];
private _towReason = _record getOrDefault ["towReason", ""];
if (_towReason isNotEqualTo "") then {
    private _towText = format [LLSTRING(Vehicle_TowEntry), _record getOrDefault ["towedAt", ""], _towReason, _record getOrDefault ["towedBy", ""]];
    _notes = [format ["%1<br/>%2", _towText, _notes], _towText] select (_notes isEqualTo "");
};
(_display displayCtrl IDC_TABLET_VEHICLE_NOTES) ctrlSetStructuredText parseText (
    if (_notes isEqualTo "") then { "" } else { format ["<t color='#a0b0c0'>%1: %2</t>", LLSTRING(Vehicle_Notes), _notes] }
);
