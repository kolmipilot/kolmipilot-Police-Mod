#include "..\script_component.hpp"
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

GVAR(isSendingPrison) = true;
call FUNC(closePrisonModal);
[LLSTRING(Prison_Requesting), "loading"] call FUNC(setStatus);
[QGVAR(prisonRequest), [clientOwner, player, _personId]] call CBA_fnc_serverEvent;
