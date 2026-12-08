#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns the unit currently controlled for player document actions.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Controlled player or Zeus remote-control unit <OBJECT>
 *
 * Public: No
 */

private _remoteControlledUnit = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", objNull];
if (
    !isNull _remoteControlledUnit
    && {(_remoteControlledUnit getVariable ["bis_fnc_moduleRemoteControl_owner", objNull]) isEqualTo ACE_player}
) exitWith {
    _remoteControlledUnit
};

ACE_player
