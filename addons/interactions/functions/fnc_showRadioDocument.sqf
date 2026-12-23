#include "..\script_component.hpp"
/*
 * Description: Displays a short radio response to the requesting officer.
 * Arguments: 0: Officer <OBJECT>, 1: Type <STRING>, 2: Record <HASHMAP>
 * Return Value: None
 */

params [
    ["_officer", objNull, [objNull]],
    ["_type", "", [""]],
    ["_record", createHashMap, [createHashMap]]
];
if (!hasInterface || {isNull _officer} || {_officer isNotEqualTo player}) exitWith {};
if (count _record == 0) exitWith {
    [LLSTRING(Msg_NoPersonRecord), 4, _officer, 12] call ace_common_fnc_displayTextStructured;
};

private _wanted = if (_record getOrDefault ["isWanted", false]) then {
    "<t color='#ff5555'>" + LLSTRING(Radio_Yes) + "</t>"
} else {
    "<t color='#80d080'>" + LLSTRING(Radio_No) + "</t>"
};
private _document = if (_type isEqualTo "license") then {
    private _valid = if (_record getOrDefault ["drivingLicense", false]) then {
        "<t color='#80d080'>" + LLSTRING(Person_Valid) + "</t>"
    } else {
        "<t color='#ff5555'>" + LLSTRING(Person_NotValid) + "</t>"
    };
    format ["%1: %2", LLSTRING(Person_DrivingLicense), _valid]
} else {
    private _valid = if ((_record getOrDefault ["id", ""]) isNotEqualTo "") then {
        LLSTRING(Person_Valid)
    } else {
        LLSTRING(Person_NotValid)
    };
    format ["%1: %2 (%3)", LLSTRING(Document_Identity), _record getOrDefault ["fullName", ""], _valid]
};
[
    format ["<t color='#7fc8ff'>%1</t><br/>%2<br/>%3: %4",
        LLSTRING(Radio_Title), _document, LLSTRING(Radio_Wanted), _wanted],
    5, _officer, 12
] call ace_common_fnc_displayTextStructured;
