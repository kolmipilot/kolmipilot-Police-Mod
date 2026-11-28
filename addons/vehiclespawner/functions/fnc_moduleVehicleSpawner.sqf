#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Hides synchronized car templates and registers terminal spawn actions.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized objects <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_synchronizedObjects", [], [[]]],
    ["_activated", false, [true]]
];
if (!_activated || {isNull _logic}) exitWith {};

private _templates = _synchronizedObjects select {
    !isNull _x && {_x isKindOf "Car"}
};
private _terminals = _synchronizedObjects select {
    !isNull _x && {!(_x isKindOf "Car")}
};

if (isServer) then {
    if (_templates isEqualTo []) then {
        diag_log "[kolmip] Vehicle spawner module has no synchronized Car templates.";
    };
    if (_terminals isEqualTo []) then {
        diag_log "[kolmip] Vehicle spawner module has no synchronized terminal objects.";
    };

    private _registry = missionNamespace getVariable [QGVAR(spawnerRegistry), createHashMap];
    _registry set [netId _logic, [_logic, _templates, _terminals]];
    missionNamespace setVariable [QGVAR(spawnerRegistry), _registry];

    {
        _x allowDamage false;
        _x hideObjectGlobal true;
        _x enableSimulationGlobal false;
    } forEach _templates;

    {
        private _terminal = _x;
        {
            private _template = _x;
            private _jipId = format [
                "%1_%2_%3_%4",
                QGVAR(terminalAction),
                netId _logic,
                netId _terminal,
                netId _template
            ];
            [QGVAR(addTerminalAction), [_logic, _terminal, _template], _jipId] call CBA_fnc_globalEventJIP;
            [_jipId, _terminal] call CBA_fnc_removeGlobalEventJIP;
        } forEach _templates;
    } forEach _terminals;
};
