#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Updates or removes a transferred person's record and reports the result.
 *
 * Public: No
 */

params [
    ["_ticketId", "", [""]],
    ["_transferSucceeded", false, [false]]
];
if (!isServer || _ticketId isEqualTo "") exitWith {};

private _pending = missionNamespace getVariable [QGVAR(prisonPending), createHashMap];
private _request = _pending getOrDefault [_ticketId, createHashMap];
if (count _request == 0) exitWith {};
_pending deleteAt _ticketId;

private _officer = _request get "officer";
private _personId = _request get "personId";
private _respond = {
    params [["_code", "", [""]]];
    private _success = _code in ["sent_deleted", "sent_retained"];
    if (!isNull _officer) then {
        [QGVAR(prisonResponse), [_success, _code, _personId], _officer] call CBA_fnc_targetEvent;
    };
};
if (!_transferSucceeded) exitWith {
    ["transfer_failed"] call _respond;
};

private _target = _request get "target";
if (
    isNull _target
    || {!alive _target}
    || {_target getVariable [QEGVAR(database,personId), ""] isNotEqualTo _personId}
    || {_target distance2D (_request get "position") > 5}
) exitWith {
    ["transfer_failed"] call _respond;
};

private _record = ["persons", _personId] call EFUNC(database,getRecordServer);
if (count _record == 0 || {(_record getOrDefault ["netId", ""]) isNotEqualTo netId _target}) exitWith {
    ["person_missing"] call _respond;
};

private _responseCode = "";
if (missionNamespace getVariable [QGVAR(deleteRecordAfterPrison), false]) then {
    if (["persons", _personId] call EFUNC(database,deleteRecordServer)) then {
        ["persons", _personId, "delete"] call EFUNC(database,notifyChangeServer);
        _responseCode = "sent_deleted";
    };
} else {
    private _oldNotes = _record getOrDefault ["notes", ""];
    private _separator = [" | ", ""] select (_oldNotes isEqualTo "");
    private _prisonNote = format [
        "Sent to prison by %1 on %2",
        _request get "officerName",
        systemTime
    ];
    private _saveResult = ["persons", _personId, createHashMapFromArray [
        ["notes", format ["%1%2%3", _oldNotes, _separator, _prisonNote]],
        ["isImprisoned", true],
        ["sentence", _request getOrDefault ["sentence", ""]],
        ["isWanted", false],
        ["wantedReason", ""]
    ], true] call EFUNC(database,patchRecordServer);
    if (_saveResult select 0) then {
        _responseCode = "sent_retained";
    };
};

if (_responseCode isEqualTo "") exitWith {
    ["record_update_failed"] call _respond;
};
if (!isPlayer _target) then {
    deleteVehicle _target;
};
[_responseCode] call _respond;
