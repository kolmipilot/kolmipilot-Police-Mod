#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Displays the server's result for a prison transfer request.
 *
 * Public: No
 */

params [
    ["_success", false, [false]],
    ["_code", "", [""]],
    ["_personId", "", [""]]
];
GVAR(isSendingPrison) = false;

private _message = switch (_code) do {
    case "sent_deleted": {LLSTRING(Prison_SentDeleted)};
    case "sent_retained": {LLSTRING(Prison_SentRetained)};
    case "already_imprisoned": {LLSTRING(Prison_AlreadyImprisoned)};
    case "no_area": {LLSTRING(Prison_NoArea)};
    case "person_missing": {LLSTRING(Prison_PersonMissing)};
    case "person_unavailable": {LLSTRING(Prison_PersonUnavailable)};
    case "not_civilian": {LLSTRING(Prison_NotCivilian)};
    case "unauthorized": {LLSTRING(Prison_Unauthorized)};
    case "record_update_failed": {LLSTRING(Prison_RecordUpdateFailed)};
    case "transfer_failed": {LLSTRING(Prison_TransferFailed)};
    default {LLSTRING(Prison_RequestFailed)};
};
[_message, ["error", "success"] select _success] call FUNC(setStatus);
