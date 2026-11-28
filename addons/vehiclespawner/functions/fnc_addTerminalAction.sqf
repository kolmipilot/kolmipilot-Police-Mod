#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Adds a vanilla scroll-menu action to spawn a synchronized vehicle template.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Terminal object <OBJECT>
 * 2: Vehicle template <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_terminal", objNull, [objNull]],
    ["_template", objNull, [objNull]]
];
if (!hasInterface || {isNull _logic} || {isNull _terminal} || {isNull _template}) exitWith {};

private _actionKey = format ["%1_%2_%3", netId _logic, netId _terminal, netId _template];
private _actionKeys = _terminal getVariable [QGVAR(terminalActionKeys), []];
if (_actionKey in _actionKeys) exitWith {};

private _vehicleName = getText (configOf _template >> "displayName");
if (_vehicleName isEqualTo "") then {
    _vehicleName = typeOf _template;
};
private _condition = format ["alive _this && {[_this] call %1}", QEFUNC(common,isPolice)];

_terminal addAction [
    format [LLSTRING(Action_SpawnVehicle), _vehicleName],
    {
        params ["_terminal", "_caller", "_actionId", "_arguments"];
        _arguments params ["_module", "_template"];
        [QGVAR(spawnRequestServer), [clientOwner, _caller, _terminal, _module, _template]] call CBA_fnc_serverEvent;
    },
    [_logic, _template],
    10,
    true,
    true,
    "",
    _condition,
    5
];

_actionKeys pushBack _actionKey;
_terminal setVariable [QGVAR(terminalActionKeys), _actionKeys];
