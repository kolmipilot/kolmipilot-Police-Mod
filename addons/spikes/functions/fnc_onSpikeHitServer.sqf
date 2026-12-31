#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Disables a strip after a hit when strips are single use.
 *
 * Arguments:
 * 0: Spike strip <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_spike", objNull, [objNull]]];
if (!isServer || {isNull _spike} || GVAR(reusableAfterHit) || {_spike getVariable [QGVAR(isUsed), false]}) exitWith {};
_spike setVariable [QGVAR(isUsed), true];

// The rear wheels of the same vehicle still have to pass.
[{
    params ["_spike"];
    if (!isNull _spike) then { _spike setDamage 1 };
}, [_spike], 1.5] call CBA_fnc_waitAndExecute;
[{
    deleteVehicle (_this select 0);
}, [_spike], 30] call CBA_fnc_waitAndExecute;
