#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks that the sender controls the unit and may use the police database.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Client unit <OBJECT>
 *
 * Return Value:
 * Authorized <BOOL>
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_clientUnit", objNull, [objNull]]
];
([_senderOwner, _clientUnit] call EFUNC(common,isValidSender))
    && {alive _clientUnit}
    && {!GVAR(requirePoliceAuth) || {[_clientUnit] call EFUNC(common,isPolice)}}
