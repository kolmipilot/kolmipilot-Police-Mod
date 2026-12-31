#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Forgets a client's incident copies after it disconnects or loses its role.
 *
 * Arguments:
 * 0: Client owner ID <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_owner", -1, [0]]];
{
    _y set [1, (_y select 1) - [_owner]];
} forEach GVAR(dispatchSnapshots);
