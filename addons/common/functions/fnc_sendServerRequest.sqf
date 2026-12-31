#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Sends a named request to the server. The server reads the sender from the engine, not from the arguments.
 *
 * Arguments:
 * 0: Request name <STRING>
 * 1: Request arguments <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_requestName", "", [""]],
    ["_arguments", [], [[]]]
];
if (_requestName isEqualTo "") exitWith {};

if (isServer) exitWith {
    if (isNil QGVAR(requestHandlers)) exitWith {};
    private _handler = GVAR(requestHandlers) getOrDefault [_requestName, {}];
    ([2] + _arguments) call _handler;
};

[_requestName, _arguments] remoteExecCall [QFUNC(receiveServerRequest), 2];
