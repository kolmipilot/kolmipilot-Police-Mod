#include "..\script_component.hpp"
/*
 * Description: Displays a vehicle's radio response to the requesting officer.
 * Arguments: 0: Officer <OBJECT>, 1: Plate <STRING>, 2: Record <HASHMAP>
 * Return Value: None
 */

params [
    ["_officer", objNull, [objNull]],
    ["_plate", "", [""]],
    ["_record", createHashMap, [createHashMap]]
];
if (!hasInterface || {isNull _officer} || {_officer isNotEqualTo player}) exitWith {};
if (count _record > 0) then {
    _plate = _record getOrDefault ["plate", _plate];
};
private _text = format [
    "<t color='#7fc8ff'>%1</t><br/>%2: %3",
    LLSTRING(Radio_Title),
    LLSTRING(Radio_Plate),
    [_plate, "—"] select (_plate isEqualTo "")
];
if (count _record == 0) then {
    _text = _text + format ["<br/>%1", LLSTRING(Msg_VehicleNotRegistered)];
} else {
    private _wanted = _record getOrDefault ["isWanted", false];
    private _status = if (_wanted) then {
        "<t color='#ff5555'>" + LLSTRING(Radio_Yes) + "</t>"
    } else {
        "<t color='#80d080'>" + LLSTRING(Radio_No) + "</t>"
    };
    _text = _text + format ["<br/>%1: %2", LLSTRING(Radio_Wanted), _status];
    private _owner = _record getOrDefault ["ownerName", ""];
    if (_owner isNotEqualTo "") then {
        _text = _text + format ["<br/>%1: %2", LLSTRING(Radio_Owner), _owner];
    };
    private _reason = _record getOrDefault ["wantedReason", ""];
    if (_wanted && {_reason isNotEqualTo ""}) then {
        _text = _text + format ["<br/>%1: %2", LLSTRING(Radio_Reason), _reason];
    };
};
[_text, 6, _officer, 12] call ace_common_fnc_displayTextStructured;
