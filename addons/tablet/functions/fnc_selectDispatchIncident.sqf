#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Displays the selected incident's details and preserved notes.
 *
 * Arguments:
 * 0: Incident list control <CONTROL>
 * 1: Selected index <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_control", controlNull, [controlNull]], ["_selectedIndex", -1, [0]]];
if (isNull _control || _selectedIndex < 0) exitWith {};
private _incidentId = _control lbData _selectedIndex;
if (_incidentId isEqualTo ROW_LOAD_OLDER) exitWith {
    [LLSTRING(Status_Searching), "loading"] call FUNC(setStatus);
    ["all"] call FUNC(requestDispatchSync);
};
GVAR(selectedDispatchIncident) = _incidentId;
private _incidentIndex = GVAR(dispatchIncidents) findIf {(_x getOrDefault ["id", ""]) isEqualTo _incidentId};
if (_incidentIndex < 0) exitWith {};
private _incident = GVAR(dispatchIncidents) select _incidentIndex;

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};
(_display displayCtrl IDC_TABLET_DISPATCH_TITLE) ctrlSetText (_incident getOrDefault ["title", ""]);
(_display displayCtrl IDC_TABLET_DISPATCH_DESCRIPTION) ctrlSetText (_incident getOrDefault ["description", ""]);
(_display displayCtrl IDC_TABLET_DISPATCH_STATUS) ctrlSetText format [
    "%1: %2",
    LLSTRING(Dispatch_Status),
    switch (_incident getOrDefault ["status", ""]) do {
        case "Open": { LLSTRING(Dispatch_StatusOpen) };
        case "In Progress": { LLSTRING(Dispatch_StatusInProgress) };
        case "Completed": { LLSTRING(Dispatch_StatusCompleted) };
        default { "" };
    }
];
private _position = _incident getOrDefault ["position", [0, 0, 0]];
private _locationText = format [
    LLSTRING(Dispatch_LocationFormat),
    round (_position select 0),
    round (_position select 1)
];
private _locationName = _incident getOrDefault ["locationName", ""];
if (_locationName isNotEqualTo "") then {
    _locationText = format ["%1, %2", _locationText, _locationName];
};
(_display displayCtrl IDC_TABLET_DISPATCH_LOCATION) ctrlSetText _locationText;

private _formatUnitNames = {
    params ["_personIds"];
    private _names = [];
    {
        private _personId = _x;
        private _rosterIndex = GVAR(dispatchRoster) findIf {(_x getOrDefault ["id", ""]) isEqualTo _personId};
        _names pushBack (if (_rosterIndex >= 0) then {(GVAR(dispatchRoster) select _rosterIndex) getOrDefault ["name", _personId]} else {_personId});
    } forEach _personIds;
    if (_names isEqualTo []) then { LLSTRING(Dispatch_None) } else { _names joinString ", " }
};
(_display displayCtrl IDC_TABLET_DISPATCH_ASSIGNED) ctrlSetText format [
    "%1: %2%5%3: %4",
    LLSTRING(Dispatch_AssignedUnits),
    [_incident getOrDefault ["assignedUnits", []]] call _formatUnitNames,
    LLSTRING(Dispatch_AssignedEMS),
    [_incident getOrDefault ["assignedEMSUnits", []]] call _formatUnitNames,
    endl
];
(_display displayCtrl IDC_TABLET_DISPATCH_RESPONDERS) ctrlSetText format [
    "%1: %2%6%3 (%4): %5",
    LLSTRING(Dispatch_RespondingUnits),
    [_incident getOrDefault ["respondingUnits", []]] call _formatUnitNames,
    LLSTRING(Dispatch_RespondingEMS),
    switch (_incident getOrDefault ["emsStatus", "Not Requested"]) do {
        case "Requested": { LLSTRING(Dispatch_EMSRequested) };
        case "Responding": { LLSTRING(Dispatch_EMSResponding) };
        case "Completed": { LLSTRING(Dispatch_EMSCompleted) };
        default { LLSTRING(Dispatch_EMSNotRequested) };
    },
    [_incident getOrDefault ["respondingEMSUnits", []]] call _formatUnitNames,
    endl
];

private _history = [];
private _closingReason = _incident getOrDefault ["closingReason", ""];
if ((toUpper (_closingReason select [0, 4])) isEqualTo "STR_") then { _closingReason = localize _closingReason };
if (_closingReason isNotEqualTo "") then {
    _history pushBack format ["%1: %2", LLSTRING(Dispatch_ClosingReason), _closingReason];
};
{
    _history pushBack format [
        "%1 (%2): %3",
        _x getOrDefault ["author", ""],
        _x getOrDefault ["date", ""],
        _x getOrDefault ["text", ""]
    ];
    private _linkedRecordId = _x getOrDefault ["linkedRecordId", ""];
    if (_linkedRecordId isNotEqualTo "") then {
        private _linkType = _x getOrDefault ["linkedRecordType", ""];
        private _linkLabel = if (_linkType isEqualTo "persons") then {
            LLSTRING(Dispatch_LinkPerson)
        } else {
            LLSTRING(Dispatch_LinkVehicle)
        };
        _history pushBack format [
            "%1: %2 (%3)",
            _linkLabel,
            _x getOrDefault ["linkedRecordName", _linkedRecordId],
            _linkedRecordId
        ];
    };
} forEach (_incident getOrDefault ["notes", []]);
(_display displayCtrl IDC_TABLET_DISPATCH_HISTORY) ctrlSetText (_history joinString endl);

private _isPolice = [player] call EFUNC(common,isPolice);
private _isEMS = [player] call EFUNC(common,isEMS);
private _isDispatcher = [player] call EFUNC(database,isDispatcher);
private _completed = (_incident getOrDefault ["status", ""]) isEqualTo "Completed";
private _respondingUnits = _incident getOrDefault ["respondingUnits", []];
private _playerPersonId = player getVariable [QEGVAR(database,personId), ""];
private _canEMSRespond = _incident getOrDefault ["emsRequested", false]
    || {_playerPersonId in (_incident getOrDefault ["assignedEMSUnits", []])};
(_display displayCtrl IDC_TABLET_DISPATCH_JOIN) ctrlEnable (
    !_completed
    && {_isPolice || {_isEMS && _canEMSRespond}}
);
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE) ctrlEnable (
    _isPolice
    && {!_completed}
    && {_playerPersonId in _respondingUnits}
);
(_display displayCtrl IDC_TABLET_DISPATCH_ASSIGN) ctrlEnable (_isDispatcher && {!_completed});
(_display displayCtrl IDC_TABLET_DISPATCH_REQUEST_EMS) ctrlEnable (
    !_completed
    && {_isDispatcher || {_isPolice && {_playerPersonId in _respondingUnits}}}
    && {!(_incident getOrDefault ["emsRequested", false])}
);
(_display displayCtrl IDC_TABLET_DISPATCH_COMPLETE_EMS) ctrlEnable (
    _isEMS
    && {_playerPersonId in (_incident getOrDefault ["respondingEMSUnits", []])}
    && {(_incident getOrDefault ["emsStatus", ""]) isEqualTo "Responding"}
);
