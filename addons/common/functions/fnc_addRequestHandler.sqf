#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Registers server code for a named client request.
 *
 * Arguments:
 * 0: Request name <STRING>
 * 1: Handler, called with [senderOwner] + request arguments <CODE>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_requestName", "", [""]],
    ["_handler", {}, [{}]]
];
if (!isServer || _requestName isEqualTo "") exitWith {};

if (isNil QGVAR(requestHandlers)) then {
    GVAR(requestHandlers) = createHashMap;
};
GVAR(requestHandlers) set [_requestName, _handler];
