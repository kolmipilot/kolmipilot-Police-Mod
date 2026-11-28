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
 *
 * Return Value:
 * Request ID <STRING>
 *
 * Public: No
 */

params [
    ["_eventName", "", [""]],
    ["_eventArgs", [], [[]]],
    ["_callback", {}, [{}]],
    ["_customArgs", []]
];

if (_eventName isEqualTo "") exitWith { "" };

private _requestId = [_callback, _customArgs] call FUNC(sendRequest);
[_eventName, [_requestId] + _eventArgs] call CBA_fnc_serverEvent;

_requestId
