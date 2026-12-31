#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Appends one charge to a person record on the server.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Request ID <STRING>
 * 2: Client unit <OBJECT>
 * 3: Person ID <STRING>
 * 4: Title <STRING>
 * 5: Notes <STRING>
 * 6: Severity 1-5 <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requestId", "", [""]],
    ["_clientUnit", objNull, [objNull]],
    ["_personId", "", [""]],
    ["_title", "", [""]],
    ["_notes", "", [""]],
    ["_severity", 1, [0]]
];
if (!isServer || _requestId isEqualTo "") exitWith {};

private _result = [false, createHashMap];
if (
    [_senderOwner, _clientUnit] call FUNC(isAuthorizedServer)
    && {_title isNotEqualTo ""}
    && {count _title <= 200}
    && {count _notes <= 1000}
) then {
    _result = [_personId, _title, _notes, _severity, name _clientUnit] call FUNC(addCrimeServer);
};
[_senderOwner, _requestId, _result select 0, [_personId, _result select 1]] call FUNC(replyServer);
