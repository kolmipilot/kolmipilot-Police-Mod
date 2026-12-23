#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Retains a unit's name before the engine discards corpse identity.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (!isServer || {isNull _unit} || {!alive _unit} || {_unit isKindOf "Animal"}) exitWith {};

private _identityName = name _unit;
if (_identityName isNotEqualTo "" && {_identityName isNotEqualTo "Error: No unit"}) then {
    _unit setVariable [QGVAR(cachedIdentityName), _identityName, true];
};
if (isPlayer _unit) then {
    _unit setVariable [QGVAR(cachedIdentityUid), getPlayerUID _unit, true];
};
