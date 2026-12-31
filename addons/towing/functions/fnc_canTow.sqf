#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks if an officer can have a vehicle towed. Wrecks can be towed too.
 *
 * Arguments:
 * 0: Officer <OBJECT>
 * 1: Vehicle <OBJECT>
 *
 * Return Value:
 * Can tow <BOOL>
 *
 * Public: No
 */

params [["_officer", objNull, [objNull]], ["_vehicle", objNull, [objNull]]];
GVAR(enabled)
    && {!isNull _vehicle}
    && {!(_vehicle isKindOf "CAManBase")}
    && {_vehicle isKindOf "LandVehicle" || {_vehicle isKindOf "Air"} || {_vehicle isKindOf "Ship"}}
    && {crew _vehicle isEqualTo []}
    && {abs speed _vehicle < 1}
    && {!(_vehicle getVariable [QGVAR(isTowed), false])}
    && {!(_vehicle getVariable [QGVAR(isPending), false])}
    && {_officer distance _vehicle <= (TOW_DISTANCE + sizeOf typeOf _vehicle / 2)}
    && {[_officer] call EFUNC(interactions,canUsePoliceActions)}
