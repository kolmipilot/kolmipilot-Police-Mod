#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates a prison transfer acknowledgement from the unit's owning client.
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_ticketId", "", [""]],
    ["_target", objNull, [objNull]],
    ["_success", false, [false]]
];
if (
    !isServer
    || {_ticketId isEqualTo ""}
    || {isNull _target}
    || {owner _target != _senderOwner}
    || {remoteExecutedOwner > 0 && {remoteExecutedOwner != _senderOwner}}
) exitWith {};

private _pending = missionNamespace getVariable [QGVAR(prisonPending), createHashMap];
private _request = _pending getOrDefault [_ticketId, createHashMap];
if (count _request == 0 || {(_request get "target") isNotEqualTo _target}) exitWith {};

if (_success && {_target distance2D (_request get "position") > 5}) then {
    _success = false;
};
[_ticketId, _success] call FUNC(completePrisonTransferServer);
