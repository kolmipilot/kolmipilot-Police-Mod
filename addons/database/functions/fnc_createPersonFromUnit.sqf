#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Extracts identity information from an in-game unit and creates a person record.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Overrides <HASHMAP> (Default: empty HashMap)
 *
 * Return Value:
 * Person HashMap <HASHMAP>
 *
 * Example:
 * private _person = [_unit] call FUNC(createPersonFromUnit);
 *
 * Public: Yes
 */

params [
    ["_unit", objNull, [objNull]],
    ["_overrides", createHashMap, [createHashMap]]
];

if (isNull _unit) exitWith { createHashMap };

private _fullName = if (alive _unit) then {
    name _unit
} else {
    _unit getVariable [QGVAR(cachedIdentityName), ""]
};
private _parts = _fullName splitString " ";
private _firstName = if (_parts isNotEqualTo []) then { _parts select 0 } else { _fullName };
private _lastName = if (count _parts > 1) then { (_parts select [1, count _parts]) joinString " " } else { "" };

private _uid = if (isPlayer _unit && {alive _unit}) then {
    getPlayerUID _unit
} else {
    _unit getVariable [QGVAR(cachedIdentityUid), ""]
};
private _isPlayer = isPlayer _unit || {_uid isNotEqualTo ""};

private _existingId = _unit getVariable [QGVAR(personId), ""];
private _id = if (_existingId isNotEqualTo "") then {
    _existingId
} else {
    if (_uid isNotEqualTo "") then {
        format ["P_UID_%1", _uid]
    } else {
        format ["P_AI_%1_%2", round (diag_tickTime * 10), round (random 99999)]
    };
};

private _person = [_id, _firstName, _lastName] call FUNC(createPersonData);

private _isPolice = [_unit] call EFUNC(common,isPolice);
private _isEMS = [_unit] call EFUNC(common,isEMS);
private _isWanted = _unit getVariable [QGVAR(isWanted), false];
private _role = switch (true) do {
    case _isPolice: { "police" };
    case _isEMS: { "ems" };
    case _isWanted: { "wanted" };
    default { _unit getVariable [QGVAR(personRole), "civilian"] };
};

_person set ["isPlayer", _isPlayer];
_person set ["uid", _uid];
_person set ["face", face _unit];
_person set ["speaker", speaker _unit];
_person set ["isPolice", _isPolice];
_person set ["isEMS", _isEMS];
_person set ["personRole", _role];
_person set ["isWanted", _isWanted];
_person set ["wantedReason", _unit getVariable [QGVAR(wantedReason), ""]];
_person set ["drivingLicense", _unit getVariable [QGVAR(drivingLicense), true]];
_person set ["gunLicense", _unit getVariable [QGVAR(gunLicense), false]];
_person set ["netId", netId _unit];

// Apply any overrides provided by caller
{
    _person set [_x, _y];
} forEach _overrides;

_person
