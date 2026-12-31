#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Translates stringtable keys in an incident to the client's language.
 *
 * Arguments:
 * 0: Incident, changed in place <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_incident"];
{
    private _text = _incident getOrDefault [_x, ""];
    if ((toUpper (_text select [0, 4])) isEqualTo "STR_") then {
        _incident set [_x, localize _text];
    };
} forEach ["title", "description"];
