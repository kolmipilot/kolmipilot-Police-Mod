#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies the 3DEN isPolice attribute, registering the unit as a police officer in the database and registering their vehicle as a police car.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Is police <BOOL> (Default: true)
 *
 * Return Value:
 * Success <BOOL>
 *
 * Example:
 * [this, true] call kolmip_database_fnc_setConfiguredPolice;
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_isPolice", true, [true]]
];

if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")}) exitWith { false };

[_unit, _isPolice] call EFUNC(common,setPolice);

if (_isPolice) then {
    [_unit, 3, ""] call FUNC(registerConfiguredPerson);
    [_unit, "police"] call FUNC(registerAssignedRoleVehicle);
};

true
