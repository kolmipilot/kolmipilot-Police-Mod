#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Translates a line and its arguments. An argument can be text, a stringtable key or a list of [class, amount] pairs.
 *
 * Arguments:
 * 0: Stringtable key or text <STRING>
 * 1: Arguments <ARRAY>
 *
 * Return Value:
 * Text <STRING>
 *
 * Public: No
 */

params ["_key", ["_arguments", []]];
private _fnc_localize = {
    params ["_text"];
    if ((toUpper (_text select [0, 4])) isEqualTo "STR_") then { localize _text } else { _text }
};
private _values = _arguments apply {
    if (_x isEqualType []) then {
        (_x apply {
            _x params ["_className", "_amount"];
            private _name = "";
            {
                private _config = configFile >> _x >> _className;
                if (isClass _config) exitWith { _name = getText (_config >> "displayName") };
            } forEach ["CfgWeapons", "CfgMagazines", "CfgVehicles", "CfgGlasses"];
            format ["%1x %2", _amount, _name]
        }) joinString ", "
    } else {
        if (_x isEqualType "") then { [_x] call _fnc_localize } else { str _x }
    }
};
format ([[_key] call _fnc_localize] + _values)
