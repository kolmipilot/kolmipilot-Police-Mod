#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Requests the server's current dispatch incident and assignable-unit snapshot.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!hasInterface || {isNull player}) exitWith {};
[QGVAR(dispatchRequestServer), [clientOwner, player, "sync", createHashMap]] call CBA_fnc_serverEvent;
