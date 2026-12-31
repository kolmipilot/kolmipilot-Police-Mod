#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Checks an existing vehicle record or dynamically registers the vehicle during an explicit check.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle || {!alive _vehicle} || {_vehicle isKindOf "CAManBase"}) exitWith {};
if (EGVAR(database,requirePoliceAuth) && {!([player] call EFUNC(common,isPolice))}) exitWith {};

[_vehicle] call EFUNC(interactions,registerEncounterVehicle);
