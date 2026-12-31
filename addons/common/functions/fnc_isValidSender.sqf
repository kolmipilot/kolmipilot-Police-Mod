#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks that a player unit belongs to the machine that sent the current request.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Unit named in the request <OBJECT>
 *
 * Return Value:
 * Sender controls the unit <BOOL>
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_unit", objNull, [objNull]]
];
if (!isServer || {isNull _unit}) exitWith { false };

if (isRemoteExecuted) exitWith {
    isPlayer _unit && {owner _unit == _senderOwner}
};

// Hosted server and single player
local _unit && {isPlayer _unit || {!isMultiplayer}}
