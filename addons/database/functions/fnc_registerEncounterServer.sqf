#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds or creates the record of an encountered person.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * Person record; only fullName is set when registration is disabled <HASHMAP>
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")}) exitWith { createHashMap };

private _personId = _unit getVariable [QGVAR(personId), ""];
if (_personId isEqualTo "") then {
    _personId = ["persons", "netId", netId _unit] call FUNC(findRecordIdServer);
};
if (_personId isEqualTo "") then {
    private _uid = if (isPlayer _unit) then { getPlayerUID _unit } else { _unit getVariable [QGVAR(cachedIdentityUid), ""] };
    _personId = ["persons", "uid", _uid] call FUNC(findRecordIdServer);
};

private _record = ["persons", _personId] call FUNC(getRecordServer);
if (count _record > 0) exitWith { _record };

_record = [_unit] call FUNC(createPersonFromUnit);
if (!GVAR(enableEncounterRegistration)) exitWith {
    createHashMapFromArray [["fullName", _record getOrDefault ["fullName", ""]]]
};

_personId = _record get "id";
_unit setVariable [QGVAR(personId), _personId, true];
if !((["persons", _record] call FUNC(setRecordServer)) select 0) exitWith { createHashMap };
["persons", _personId, "save"] call FUNC(notifyChangeServer);

["persons", _personId] call FUNC(getRecordServer)
