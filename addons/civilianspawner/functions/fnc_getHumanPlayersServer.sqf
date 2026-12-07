#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns alive human player units, excluding headless clients and virtual entities.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Array of player objects <ARRAY>
 *
 * Public: No
 */

private _players = allPlayers select {
    alive _x
    && {!(_x isKindOf "HeadlessClient_F")}
    && {!(_x isKindOf "VirtualMan_F")}
};

if (!isMultiplayer && {_players isEqualTo []} && {!isNull player} && {alive player}) then {
    _players = [player];
};

_players
