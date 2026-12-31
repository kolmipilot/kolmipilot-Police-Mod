#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Sends a client database request and tracks its asynchronous callback.
 *
 * Arguments:
 * 0: Server event name <STRING>
 * 1: Event arguments excluding request ID <ARRAY>
 * 2: Callback code <CODE>
 * 3: Callback custom arguments <ANY>
 * 4: Data passed to the callback when the server does not answer <ANY>
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Public: No
 */

params [
    ["_requestName", "", [""]],
    ["_requestArgs", [], [[]]],
    ["_callback", {}, [{}]],
    ["_customArgs", []],
    ["_failureData", createHashMap]
];

if (!hasInterface || _requestName isEqualTo "") exitWith { "" };

private _requestId = [_callback, _customArgs, _failureData] call FUNC(sendRequest);
[_requestName, [_requestId] + _requestArgs] call EFUNC(common,sendServerRequest);

_requestId
