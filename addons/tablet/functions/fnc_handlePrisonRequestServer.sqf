#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates an officer's prison request and routes the transfer to the unit owner.
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_personId", "", [""]]
];
if (!isServer) exitWith {};

private _respond = {
    params [["_code", "", [""]]];
    private _success = _code in ["sent_deleted", "sent_retained"];
    if (!isNull _officer) then {
        [QGVAR(prisonResponse), [_success, _code, _personId], _officer] call CBA_fnc_targetEvent;
    };
};
private _localServerRequest = remoteExecutedOwner == 0 && {!isNull _officer} && {local _officer};
if (
    isNull _officer
    || {!isPlayer _officer}
    || {!alive _officer}
    || {!_localServerRequest && {_senderOwner <= 0}}
    || {!_localServerRequest && {owner _officer != _senderOwner}}
    || {remoteExecutedOwner > 0 && {remoteExecutedOwner != _senderOwner}}
) exitWith {
    ["invalid_request"] call _respond;
};

if !([_officer] call EFUNC(common,isPolice)) exitWith {
    ["unauthorized"] call _respond;
};
if (_personId isEqualTo "" || {count _personId > 100}) exitWith {
    ["invalid_request"] call _respond;
};

private _record = ["persons", _personId] call EFUNC(database,getRecordServer);
if (count _record == 0) exitWith {
    ["person_missing"] call _respond;
};
if (_record getOrDefault ["isImprisoned", false]) exitWith {
    ["already_imprisoned"] call _respond;
};

private _areas = missionNamespace getVariable [QGVAR(prisonAreas), []];
if (_areas isEqualTo []) exitWith {
    ["no_area"] call _respond;
};

private _netId = _record getOrDefault ["netId", ""];
private _target = objectFromNetId _netId;
if (
    _netId isEqualTo ""
    || {isNull _target}
    || {!(_target isKindOf "CAManBase")}
    || {!alive _target}
    || {_target getVariable [QEGVAR(database,personId), ""] isNotEqualTo _personId}
    || {(_record getOrDefault ["isPlayer", false]) isNotEqualTo (isPlayer _target)}
) exitWith {
    ["person_unavailable"] call _respond;
};
if (
    _record getOrDefault ["isPolice", false]
    || {_record getOrDefault ["isEMS", false]}
    || {_record getOrDefault ["isDispatcher", false]}
    || {[_target] call EFUNC(common,isPolice)}
    || {[_target] call EFUNC(common,isEMS)}
) exitWith {
    ["not_civilian"] call _respond;
};

private _selectedArea = _areas select 0;
private _closestDistance = _officer distance2D (_selectedArea get "position");
{
    private _distance = _officer distance2D (_x get "position");
    if (_distance < _closestDistance) then {
        _selectedArea = _x;
        _closestDistance = _distance;
    };
} forEach _areas;

private _center = _selectedArea get "position";
private _destination = [
    (_center select 0) + (random (_selectedArea get "width")) - ((_selectedArea get "width") / 2),
    (_center select 1) + (random (_selectedArea get "depth")) - ((_selectedArea get "depth") / 2),
    _center select 2
];

if (local _target && {!isNull objectParent _target}) then {
    moveOut _target;
};

private _counter = (missionNamespace getVariable [QGVAR(prisonTicketCounter), 0]) + 1;
missionNamespace setVariable [QGVAR(prisonTicketCounter), _counter];
private _ticketId = format ["PR_%1_%2", _counter, floor (diag_tickTime * 1000)];
private _pending = missionNamespace getVariable [QGVAR(prisonPending), createHashMap];
_pending set [_ticketId, createHashMapFromArray [
    ["officer", _officer],
    ["officerName", name _officer],
    ["personId", _personId],
    ["target", _target],
    ["position", _destination]
]];
missionNamespace setVariable [QGVAR(prisonPending), _pending];

if (local _target) then {
    _target setPosATL _destination;
    [_ticketId, true] call FUNC(completePrisonTransferServer);
} else {
    [QGVAR(prisonTeleport), [_ticketId, _target, _destination], _target] call CBA_fnc_targetEvent;
    [{
        params ["_ticketId"];
        [_ticketId, false] call FUNC(completePrisonTransferServer);
    }, [_ticketId], 15] call CBA_fnc_waitAndExecute;
};
