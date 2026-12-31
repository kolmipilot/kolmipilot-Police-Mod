#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes client-side request tracking and registers response handlers.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call FUNC(initClient);
 *
 * Public: No
 */

if (!hasInterface) exitWith {};

GVAR(pendingRequests) = createHashMap;
GVAR(requestCounter) = 0;

[QGVAR(response), {
    call FUNC(handleResponse);
}] call CBA_fnc_addEventHandler;

[{
    !isNull player && {alive player}
}, {
    [QGVAR(syncPlayerServer), [player]] call EFUNC(common,sendServerRequest);
}] call CBA_fnc_waitUntilAndExecute;
