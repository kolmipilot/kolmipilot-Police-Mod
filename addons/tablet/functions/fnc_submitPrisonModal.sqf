#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Confirms and submits a server-authorized prison transfer request.
 *
 * Public: No
 */

if (GVAR(isSendingPrison)) exitWith {};

private _personId = GVAR(prisonTargetRecordId);
if (_personId isEqualTo "") exitWith {
    call FUNC(closePrisonModal);
};

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
private _sentence = ctrlText (_display displayCtrl IDC_TABLET_MODAL_PRISON_SENTENCE);

GVAR(isSendingPrison) = true;
GVAR(prisonRequestToken) = diag_tickTime;
call FUNC(closePrisonModal);
[LLSTRING(Prison_Requesting), "loading"] call FUNC(setStatus);

// Unlock the button if the server never answers.
[{
    params ["_token"];
    if (GVAR(isSendingPrison) && {_token == GVAR(prisonRequestToken)}) then {
        [false, "", ""] call FUNC(handlePrisonResponse);
    };
}, [GVAR(prisonRequestToken)], PRISON_REQUEST_TIMEOUT] call CBA_fnc_waitAndExecute;

[QGVAR(prisonRequest), [player, _personId, _sentence]] call EFUNC(common,sendServerRequest);
