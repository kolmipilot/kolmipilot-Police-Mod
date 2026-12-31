#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Ends the conversation when the officer closes the window.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Officer <OBJECT>
 * 2: Session ID <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_sessionId", -1, [0]]
];
if !([_senderOwner, _officer] call EFUNC(common,isValidSender)) exitWith {};
private _session = GVAR(sessions) getOrDefault [_sessionId, createHashMap];
if ((_session getOrDefault ["officer", objNull]) isNotEqualTo _officer) exitWith {};
[_session] call FUNC(endSessionServer);
