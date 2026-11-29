#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Applies an independent EMS role from Eden or the Configure Person module.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Is EMS <BOOL>
 *
 * Return Value:
 * Whether the role update was applied <BOOL>
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_isEMS", false, [false]]
];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")}) exitWith { false };

// The legacy person-status selector can also designate EMS; preserve that choice.
private _effectiveIsEMS = _isEMS || {(_unit getVariable [QGVAR(personStatusValue), 0]) == 4};
[_unit, _effectiveIsEMS] call EFUNC(common,setEMS);

if (isNil QGVAR(tables)) exitWith {
    if (_effectiveIsEMS) then {
        [_unit, 0, ""] call FUNC(registerConfiguredPerson)
    } else {
        true
    }
};

private _personId = _unit getVariable [QGVAR(personId), ""];
if (_effectiveIsEMS && {_personId isEqualTo ""}) then {
    [_unit, 0, ""] call FUNC(registerConfiguredPerson);
    _personId = _unit getVariable [QGVAR(personId), ""];
};
if (_personId isEqualTo "") exitWith { true };

private _person = ["persons", _personId] call FUNC(getRecordServer);
if (count _person == 0) exitWith {
    if (_effectiveIsEMS) then {[_unit, 0, ""] call FUNC(registerConfiguredPerson)} else {true}
};
_person set ["isEMS", _effectiveIsEMS];
if (_effectiveIsEMS) then {
    if !(_person getOrDefault ["isPolice", false]) then {
        _person set ["personRole", "ems"];
    };
} else {
    if ((_person getOrDefault ["personRole", ""]) isEqualTo "ems") then {
        _person set ["personRole", ["civilian", "police"] select (_person getOrDefault ["isPolice", false])];
    };
};

private _result = ["persons", _person] call FUNC(setRecordServer);
_result params ["_success", "_recordId"];
if (_success) then {
    [QGVAR(recordChanged), ["persons", _recordId, "save"]] call CBA_fnc_globalEvent;
    [QGVAR(personRoleChanged), [_unit]] call CBA_fnc_globalEvent;
};
if (_effectiveIsEMS) then {
    [_unit, "ems"] call FUNC(registerAssignedRoleVehicle);
};
_success
