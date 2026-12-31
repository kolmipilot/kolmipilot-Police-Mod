#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Validates a hit reported by a player who drives over a strip.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Driver <OBJECT>
 * 2: Spike strip <OBJECT>
 * 3: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_unit", objNull, [objNull]],
    ["_spike", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]]
];
if (
    !([_senderOwner, _unit] call EFUNC(common,isValidSender))
    || {!(_spike isKindOf QGVAR(spikeStripDeployed))}
    || {driver _vehicle isNotEqualTo _unit}
    || {_vehicle distance _spike > 50}
) exitWith {};

[_spike] call FUNC(onSpikeHitServer);
