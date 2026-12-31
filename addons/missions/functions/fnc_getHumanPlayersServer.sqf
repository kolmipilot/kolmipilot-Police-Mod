#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns living human players.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Players <ARRAY>
 *
 * Public: No
 */

if (!isMultiplayer) exitWith { [player] select { !isNull _x && {alive _x} } };
allPlayers select { alive _x && {!(_x isKindOf "HeadlessClient_F")} && {!(_x isKindOf "VirtualMan_F")} }
