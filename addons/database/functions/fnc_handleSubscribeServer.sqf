#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds or removes a client from record change notifications.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Client unit <OBJECT>
 * 2: Subscribe <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_clientUnit", objNull, [objNull]],
    ["_subscribe", false, [false]]
];
if (!_subscribe) exitWith {
    GVAR(subscribers) deleteAt _senderOwner;
};
if !([_senderOwner, _clientUnit] call FUNC(isAuthorizedServer)) exitWith {};
GVAR(subscribers) set [_senderOwner, _clientUnit];
