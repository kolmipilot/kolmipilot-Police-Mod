#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Mirrors person record status onto the matching unit.
 *
 * Arguments:
 * 0: Person record <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_record", createHashMap, [createHashMap]]];
if (!isServer) exitWith {};

private _unit = objectFromNetId (_record getOrDefault ["netId", ""]);
if (isNull _unit || {(_unit getVariable [QGVAR(personId), ""]) isNotEqualTo (_record getOrDefault ["id", ""])}) exitWith {};

// Suspect status stays on the server.
_unit setVariable [QGVAR(isWanted), _record getOrDefault ["isWanted", false]];
_unit setVariable [QGVAR(wantedReason), _record getOrDefault ["wantedReason", ""]];

// Players need their licenses locally for the document menu.
{
    private _value = _record getOrDefault [_x, false];
    private _variable = format ["%1_%2", QUOTE(ADDON), _x];
    if ((_unit getVariable [_variable, objNull]) isNotEqualTo _value) then {
        _unit setVariable [_variable, _value, isPlayer _unit];
    };
} forEach ["drivingLicense", "gunLicense"];
