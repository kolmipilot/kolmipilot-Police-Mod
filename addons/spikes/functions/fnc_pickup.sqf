#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Retrieves / packs up a deployed spike strip object.
 *
 * Arguments:
 * 0: Spike strip object <OBJECT>
 * 1: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_spike, player] call kolmip_spikes_fnc_pickup;
 *
 * Public: Yes
 */

params [
    ["_spike", objNull, [objNull]],
    ["_unit", player, [objNull]]
];

if !([_spike, _unit] call FUNC(canPickup)) exitWith {};

_unit playActionNow "PutDown";

// The server removes the strip and then returns the item, so two players cannot pick up the same strip.
[QGVAR(deleteSpikeStripServer), [_unit, _spike]] call EFUNC(common,sendServerRequest);
