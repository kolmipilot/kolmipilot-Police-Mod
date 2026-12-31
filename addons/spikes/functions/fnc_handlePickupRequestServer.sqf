#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Validates a pickup, removes the strip and returns the item.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Player unit <OBJECT>
 * 2: Spike strip <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_unit", objNull, [objNull]],
    ["_spike", objNull, [objNull]]
];
if (
    !([_senderOwner, _unit] call EFUNC(common,isValidSender))
    || {!alive _unit}
    || {!alive _spike}
    || {!(_spike isKindOf QGVAR(spikeStripDeployed))}
    || {_unit distance _spike > 6}
) exitWith {};

[_spike] call FUNC(deleteSpikeStripServer);
[QGVAR(pickupConfirmed), [_unit], _unit] call CBA_fnc_targetEvent;
