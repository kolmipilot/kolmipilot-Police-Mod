#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Reports the server's result for a dispatch action in the tablet status bar.
 *
 * Arguments:
 * 0: Request succeeded <BOOL>
 * 1: Result code <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_success", false, [false]],
    ["_code", "", [""]]
];
TRACE_2("Dispatch server response: success=%1 code=%2",_success,_code);
if (_success && {_code isEqualTo "created"}) then {
    call FUNC(closeDispatchCreateModal);
};

private _message = switch (_code) do {
    case "synced": { LLSTRING(Dispatch_ResponseSynced) };
    case "created": { LLSTRING(Dispatch_ResponseCreated) };
    case "assigned": { LLSTRING(Dispatch_ResponseAssigned) };
    case "joined": { LLSTRING(Dispatch_ResponseJoined) };
    case "completed": { LLSTRING(Dispatch_ResponseCompleted) };
    case "ems_requested": { LLSTRING(Dispatch_EMSRequestSent) };
    case "ems_completed": { LLSTRING(Dispatch_EMSCompleteSent) };
    case "invalid": { LLSTRING(Dispatch_ResponseInvalid) };
    case "invalid_assignment": { LLSTRING(Dispatch_ResponseInvalidAssignment) };
    case "invalid_closing": { LLSTRING(Dispatch_ValidationClosing) };
    case "invalid_link": { LLSTRING(Dispatch_ResponseInvalidLink) };
    case "not_found": { LLSTRING(Dispatch_ResponseNotFound) };
    case "not_responder": { LLSTRING(Dispatch_ResponseNotResponder) };
    case "not_ems_responder": { LLSTRING(Dispatch_ResponseNotEMSResponder) };
    case "ems_already_requested": { LLSTRING(Dispatch_ResponseEMSAlreadyRequested) };
    case "unauthorized": { LLSTRING(Dispatch_ResponseUnauthorized) };
    case "registration_error";
    case "database_error";
    case "save_failed": { LLSTRING(Dispatch_ResponseSaveFailed) };
    default { LLSTRING(Dispatch_ResponseFailed) };
};
private _statusType = ["error", "success"] select _success;
[_message, _statusType] call FUNC(setStatus);
