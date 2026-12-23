#include "..\script_component.hpp"
/*
 * Description: Checks whether a police player can query a nearby vehicle by radio.
 * Arguments: 0: Officer <OBJECT>, 1: Vehicle <OBJECT>
 * Return Value: Can check <BOOL>
 */

params [
    ["_officer", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]]
];
GVAR(enableRadioCheck)
    && {!isNull _officer}
    && {isPlayer _officer}
    && {alive _officer}
    && {!(_officer getVariable ["ace_isUnconscious", false])}
    && {[_officer] call EFUNC(common,isPolice)}
    && {!isNull _vehicle}
    && {(_vehicle isKindOf "LandVehicle") || {_vehicle isKindOf "Air"} || {_vehicle isKindOf "Ship"}}
    && {_officer distance _vehicle <= 12}
