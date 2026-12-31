#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns the record of an encountered person, creating it when encounter registration is enabled.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Request ID <STRING>
 * 2: Client unit <OBJECT>
 * 3: Person <OBJECT>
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
    ["_unit", objNull, [objNull]]
];
if (!isServer || _requestId isEqualTo "") exitWith {};

if (
    !([_senderOwner, _clientUnit] call FUNC(isAuthorizedServer))
    || {isNull _unit}
    || {!(_unit isKindOf "CAManBase")}
    || {_unit isKindOf "Animal"}
    || {_clientUnit distance _unit > MAX_ENCOUNTER_DISTANCE}
) exitWith {
    [_senderOwner, _requestId, false, ["", createHashMap]] call FUNC(replyServer);
};

private _record = [_unit] call FUNC(registerEncounterServer);
// With registration disabled the officer still learns the name from the ID card.
[_senderOwner, _requestId, (_record getOrDefault ["id", ""]) isNotEqualTo "", [_record getOrDefault ["id", ""], _record]] call FUNC(replyServer);
