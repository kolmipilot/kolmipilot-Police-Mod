#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers a pending request with a callback and returns a unique request ID.
 *
 * Arguments:
 * 0: Callback code <CODE>
 * 1: Custom arguments passed to callback <ANY>
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Example:
 * private _reqId = [_callback, _args] call FUNC(sendRequest);
 *
 * Public: No
 */

params [
    ["_callback", {}, [{}]],
    ["_customArgs", []],
    ["_failureData", createHashMap]
];

GVAR(requestCounter) = GVAR(requestCounter) + 1;
private _requestId = format ["REQ_%1", GVAR(requestCounter)];
GVAR(pendingRequests) set [_requestId, [_callback, _customArgs]];

// A lost reply must not leave the caller waiting forever.
[{
    params ["_requestId", "_failureData"];
    if (_requestId in GVAR(pendingRequests)) then {
        [_requestId, false, _failureData] call FUNC(handleResponse);
    };
}, [_requestId, _failureData], REQUEST_TIMEOUT] call CBA_fnc_waitAndExecute;

_requestId
