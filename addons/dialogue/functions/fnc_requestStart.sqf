#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Asks the server to start a conversation.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_person", objNull, [objNull]]];
if (isNull _person) exitWith {};
[QGVAR(start), [player, _person]] call EFUNC(common,sendServerRequest);
