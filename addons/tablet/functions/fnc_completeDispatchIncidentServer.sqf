#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Closes a dispatch incident with a reason or a note.
 *
 * Arguments:
 * 0: Requesting unit <OBJECT>
 * 1: Incident ID, reason, note and linked record <ARRAY>
 * 2: Unit is police <BOOL>
 *
 * Return Value:
 * Success and response code <ARRAY>
 *
 * Public: No
 */

params ["_unit", "_data", "_isPolice"];
if (!_isPolice || {!(_data isEqualType [])} || {count _data < 3}) exitWith {
    [false, "unauthorized"]
};
if (
    !((_data select 0) isEqualType "")
    || {!((_data select 1) isEqualType "")}
    || {!((_data select 2) isEqualType "")}
    || {count _data > 3 && {!((_data select 3) isEqualType "")}}
    || {count _data > 4 && {!((_data select 4) isEqualType "")}}
) exitWith {
    [false, "invalid"]
};
_data params [
    ["_incidentId", "", [""]],
    ["_closingReason", "", [""]],
    ["_noteText", "", [""]],
    ["_linkType", "", [""]],
    ["_linkId", "", [""]]
];
if (
    count _closingReason > 500
    || {count _noteText > 700}
    || {_closingReason isEqualTo "" && _noteText isEqualTo ""}
) exitWith {
    [false, "invalid_closing"]
};
private _linkedRecordName = "";
private _linkValidationFailure = "";
if (_linkType isNotEqualTo "" || _linkId isNotEqualTo "") then {
    if !(_linkType in ["persons", "vehicles"]) then {
        _linkValidationFailure = "unsupported_type";
    };
    if (_linkValidationFailure isEqualTo "" && _linkId isEqualTo "") then {
        _linkValidationFailure = "missing_record_id";
    };
    if (_linkValidationFailure isEqualTo "" && {count _linkId > 80}) then {
        _linkValidationFailure = "record_id_too_long";
    };
    if (_linkValidationFailure isEqualTo "" && _noteText isEqualTo "") then {
        _linkValidationFailure = "note_required";
    };
    if (_linkValidationFailure isEqualTo "") then {
        private _linkedRecord = [_linkType, _linkId] call EFUNC(database,getRecordServer);
        if (count _linkedRecord == 0) then {
            _linkValidationFailure = "record_not_found";
        } else {
            _linkedRecordName = if (_linkType isEqualTo "persons") then {
                _linkedRecord getOrDefault ["fullName", _linkId]
            } else {
                _linkedRecord getOrDefault ["plate", _linkedRecord getOrDefault ["vehicleId", _linkId]]
            };
        };
    };
};
if (_linkValidationFailure isNotEqualTo "") exitWith {
    TRACE_2("Dispatch completion rejected linked record: type=%1 reason=%2",_linkType,_linkValidationFailure);
    [false, "invalid_link"]
};

private _incident = ["incidents", _incidentId] call EFUNC(database,getRecordServer);
private _personId = _unit getVariable [QEGVAR(database,personId), ""];
if (
    count _incident == 0
    || {(_incident getOrDefault ["status", ""]) isEqualTo "Completed"}
    || {!(_personId in (_incident getOrDefault ["respondingUnits", []]))}
) exitWith {
    [false, "not_responder"]
};

if (_closingReason isNotEqualTo "") then {
    _incident set ["closingReason", _closingReason];
};
if (_noteText isNotEqualTo "") then {
    private _notes = _incident getOrDefault ["notes", []];
    _notes pushBack createHashMapFromArray [
        ["author", name _unit],
        ["date", call EFUNC(database,getDateText)],
        ["text", _noteText],
        ["linkedRecordType", _linkType],
        ["linkedRecordId", _linkId],
        ["linkedRecordName", _linkedRecordName]
    ];
    _incident set ["notes", _notes];
};
_incident set ["status", "Completed"];
private _saveResult = ["incidents", _incident] call EFUNC(database,setRecordServer);
if (_saveResult select 0) then {
    [_incident] call FUNC(updateDispatchIncidentServer);
    {
        private _responder = [_x] call FUNC(getDispatchUnitServer);
        if (!isNull _responder) then {
            [QGVAR(dispatchCompleteTask), [_incident getOrDefault ["id", ""]], _responder] call CBA_fnc_targetEvent;
        };
    } forEach ((_incident getOrDefault ["respondingUnits", []]) + (_incident getOrDefault ["respondingEMSUnits", []]));
    [true, "completed"]
} else {
    [false, "save_failed"]
};
