#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Entry point for all client requests. Only runs when remotely executed by a client.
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
if (!isServer || {!isRemoteExecuted} || {isNil QGVAR(requestHandlers)}) exitWith {};

private _senderOwner = remoteExecutedOwner;
if (_senderOwner <= 2 || {!(_requestName in GVAR(requestHandlers))}) exitWith {};

([_senderOwner] + _arguments) call (GVAR(requestHandlers) get _requestName);
