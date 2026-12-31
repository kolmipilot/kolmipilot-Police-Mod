#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Sends the result of a database request back to its sender.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Request ID <STRING>
 * 2: Success <BOOL>
 * 3: Reply data <ANY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_senderOwner", "_requestId", "_success", "_data"];

if (GVAR(debug)) then {
    GVAR(stats) params ["_replies", "_characters"];
    _replies = _replies + 1;
    _characters = _characters + count str _data;
    GVAR(stats) = [_replies, _characters];
    if (_replies mod 25 == 0) then {
        [format ["Sent %1 replies, about %2 characters each", _replies, round (_characters / _replies)]] call FUNC(log);
    };
};
[QGVAR(response), [_requestId, _success, _data], _senderOwner] call CBA_fnc_ownerEvent;
