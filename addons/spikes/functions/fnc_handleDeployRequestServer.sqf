#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Validates and places a strip for a player.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Player unit <OBJECT>
 * 2: Position ATL <ARRAY>
 * 3: Direction <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_unit", objNull, [objNull]],
    ["_position", [], [[]], 3],
    ["_direction", 0, [0]]
];
if (
    !GVAR(enableSpikes)
    || {!([_senderOwner, _unit] call EFUNC(common,isValidSender))}
    || {!alive _unit}
    || {!isNull objectParent _unit}
    || {_unit distance2D _position > 8}
) exitWith {};

[_unit, _position, _direction] call FUNC(deploySpikeStripServer);
