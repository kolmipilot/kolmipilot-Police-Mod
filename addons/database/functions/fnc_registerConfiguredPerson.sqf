#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers a unit explicitly configured as innocent, wanted, police, or EMS in Eden or Zeus.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Status (0: preserve/default, 1: innocent, 2: wanted, 3: police, 4: ems) <NUMBER>
 * 2: Wanted reason <STRING>
 *
 * Return Value:
 * Registered <BOOL>
 *
 * Public: No
 */

params [
    ["_unit", objNull, [objNull]],
    ["_status", 0, [0]],
    ["_wantedReason", "", [""]]
];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")} || {!(_status in [0, 1, 2, 3, 4])}) exitWith { false };

[_unit] call FUNC(cacheUnitIdentity);
private _personId = _unit getVariable [QGVAR(personId), ""];
if (_personId isEqualTo "") then {
    private _uid = if (isPlayer _unit) then { getPlayerUID _unit } else { "" };
    _personId = if (_uid isNotEqualTo "") then {
        format ["P_UID_%1", _uid]
    } else {
        format ["P_AI_%1_%2", round (diag_tickTime * 10), round (random 99999)]
    };
    _unit setVariable [QGVAR(personId), _personId, true];
};

switch (_status) do {
    case 1: { // Innocent
        [_unit, false] call EFUNC(common,setPolice);
        [_unit, false] call EFUNC(common,setEMS);
        _unit setVariable [QGVAR(personStatus), "innocent", true];
        _unit setVariable [QGVAR(personRole), "civilian", true];
        _unit setVariable [QGVAR(isWanted), false, true];
        _unit setVariable [QGVAR(wantedReason), "", true];
    };
    case 2: { // Wanted
        [_unit, false] call EFUNC(common,setPolice);
        [_unit, false] call EFUNC(common,setEMS);
        _unit setVariable [QGVAR(personStatus), "wanted", true];
        _unit setVariable [QGVAR(personRole), "wanted", true];
        _unit setVariable [QGVAR(isWanted), true, true];
        _unit setVariable [QGVAR(wantedReason), _wantedReason, true];
    };
    case 3: { // Police
        [_unit, true] call EFUNC(common,setPolice);
        [_unit, false] call EFUNC(common,setEMS);
        _unit setVariable [QGVAR(personStatus), "police", true];
        _unit setVariable [QGVAR(personRole), "police", true];
        _unit setVariable [QGVAR(isWanted), false, true];
        _unit setVariable [QGVAR(wantedReason), "", true];
        _unit setVariable [QGVAR(gunLicense), true, true];
        _unit setVariable [QGVAR(drivingLicense), true, true];
    };
    case 4: { // EMS
        [_unit, false] call EFUNC(common,setPolice);
        [_unit, true] call EFUNC(common,setEMS);
        _unit setVariable [QGVAR(personStatus), "ems", true];
        _unit setVariable [QGVAR(personRole), "ems", true];
        _unit setVariable [QGVAR(isWanted), false, true];
        _unit setVariable [QGVAR(wantedReason), "", true];
        _unit setVariable [QGVAR(drivingLicense), true, true];
    };
};

if (isNil QGVAR(tables)) exitWith {
    private _pending = missionNamespace getVariable [QGVAR(pendingPersonRegistrations), []];
    _pending pushBack [_unit, _status, _wantedReason];
    missionNamespace setVariable [QGVAR(pendingPersonRegistrations), _pending];
    true
};

private _person = ["persons", _personId] call FUNC(getRecordServer);
private _isWanted = switch (_status) do {
    case 2: { true };
    case 1;
    case 3;
    case 4: { false };
    default { _person getOrDefault ["isWanted", _unit getVariable [QGVAR(isWanted), false]] };
};
private _isPolice = switch (_status) do {
    case 3: { true };
    case 1;
    case 2;
    case 4: { false };
    default { _person getOrDefault ["isPolice", [_unit] call EFUNC(common,isPolice)] };
};
private _isEMS = switch (_status) do {
    case 4: { true };
    case 1;
    case 2;
    case 3: { false };
    default { _person getOrDefault ["isEMS", [_unit] call EFUNC(common,isEMS)] };
};
private _isDispatcher = _unit getVariable [
    QGVAR(isDispatcher),
    _person getOrDefault ["isDispatcher", false]
];
private _role = switch (_status) do {
    case 1: { "civilian" };
    case 2: { "wanted" };
    case 3: { "police" };
    case 4: { "ems" };
    default { _person getOrDefault ["personRole", "civilian"] };
};

if (count _person == 0) then {
    _person = [_unit] call FUNC(createPersonFromUnit);
} else {
    private _identity = [_unit] call FUNC(createPersonFromUnit);
    {
        _person set [_x, _identity get _x];
    } forEach ["firstName", "lastName", "fullName", "isPlayer", "uid", "face", "speaker", "netId"];
};

_person set ["id", _personId];
_person set ["isWanted", _isWanted];
_person set ["isPolice", _isPolice];
_person set ["isEMS", _isEMS];
_person set ["isDispatcher", _isDispatcher];
_person set ["personRole", _role];

if (_isWanted) then {
    _person set ["wantedReason", _wantedReason];
} else {
    _person set ["wantedReason", ""];
};

if (_isPolice) then {
    _person set ["drivingLicense", true];
    _person set ["gunLicense", true];
};
if (_isEMS) then {
    _person set ["drivingLicense", true];
};

private _saveResult = ["persons", _person] call FUNC(setRecordServer);
_saveResult params ["_success", "_recordId"];
if (_success) then {
    [QGVAR(recordChanged), ["persons", _recordId, "save"]] call CBA_fnc_globalEvent;
    [QGVAR(personRoleChanged), [_unit]] call CBA_fnc_globalEvent;
};

// If registered as Police or EMS, automatically register any assigned or synchronized vehicle
if (_status == 3) then {
    [_unit, "police"] call FUNC(registerAssignedRoleVehicle);
};
if (_status == 4) then {
    [_unit, "ems"] call FUNC(registerAssignedRoleVehicle);
};

_success
