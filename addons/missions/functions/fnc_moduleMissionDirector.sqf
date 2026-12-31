#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Replaces generator settings for this mission while the module is active.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized units <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];
if (!isServer || {isNull _logic}) exitWith {};

// Mission start and trigger activation both call this function.
if (isNil QGVAR(directorSettings)) then { GVAR(directorSettings) = createHashMap };
private _attributes = [
    ["DirectorEnabled", "enabled", true],
    ["DirectorDispatchMode", "autoDispatchMode", false],
    ["DirectorMaxActive", "maxActive", false],
    ["DirectorInterval", "spawnInterval", false]
];
{
    _attributes pushBack [format ["Scenario_%1", _x], format ["enableDefault_%1", _x], true];
} forEach ["wanted_vehicle", "reckless_driving", "drug_dealing", "disturbance", "theft", "gang_shooting"];

{
    _x params ["_attribute", "_setting", "_isBool"];
    private _value = _logic getVariable [_attribute, -1];
    if (_value isEqualType "") then { _value = parseNumber _value };
    if (_activated && {_value isEqualType 0} && {_value >= 0}) then {
        GVAR(directorSettings) set [_setting, if (_isBool) then { _value > 0 } else { _value }];
    } else {
        GVAR(directorSettings) deleteAt _setting;
    };
} forEach _attributes;
