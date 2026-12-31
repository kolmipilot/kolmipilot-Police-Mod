#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Translates stringtable keys in a received record to the client's language.
 *
 * Arguments:
 * 0: Received data, changed in place <ANY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_data"];
if (_data isEqualType []) exitWith {
    { if (_x isEqualType createHashMap) then { [_x] call FUNC(localizeRecord) } } forEach _data;
};
if !(_data isEqualType createHashMap) exitWith {};

private _text = _data getOrDefault ["wantedReason", ""];
if (_text isEqualType "" && {(toUpper (_text select [0, 4])) isEqualTo "STR_"}) then {
    _data set ["wantedReason", localize _text];
};
private _towReason = _data getOrDefault ["towReason", ""];
if ((toUpper (_towReason select [0, 4])) isEqualTo "STR_") then {
    _data set ["towReason", localize _towReason];
};
{
    private _title = _x getOrDefault ["title", ""];
    if (_title isEqualType "" && {(toUpper (_title select [0, 4])) isEqualTo "STR_"}) then {
        _x set ["title", localize _title];
    };
} forEach (_data getOrDefault ["criminalRecord", []]);
