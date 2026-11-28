#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Creates or retrieves the server-only behavioral profile for an AI civilian.
 *
 * Arguments:
 * 0: Civilian unit <OBJECT>
 *
 * Return Value:
 * Behavioral profile <HASHMAP>
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (!isServer || {isNull _unit} || {!(_unit isKindOf "CAManBase")} || {isPlayer _unit}) exitWith {
    createHashMap
};

private _profile = _unit getVariable [QGVAR(civilianProfile), createHashMap];
if (_profile getOrDefault ["profileCreated", false]) exitWith { _profile };

private _person = createHashMap;
private _personId = _unit getVariable [QEGVAR(database,personId), ""];
if (_personId isNotEqualTo "") then {
    _person = ["persons", _personId] call EFUNC(database,getRecordServer);
};

if (count _person == 0) then {
    private _personsTable = ["persons"] call EFUNC(database,getTableServer);
    if (!isNil "_personsTable") then {
        private _records = _personsTable getOrDefault ["records", createHashMap];
        {
            if ((_y getOrDefault ["netId", ""]) isEqualTo (netId _unit)) exitWith {
                _person = _y;
            };
        } forEach _records;
    };
};

private _isWanted = _person getOrDefault [
    "isWanted",
    _unit getVariable [QEGVAR(database,isWanted), false]
];
private _configuredDanger = _unit getVariable [QEGVAR(database,dangerLevel), -1];
private _dangerous = if (_configuredDanger isEqualType 0 && {_configuredDanger >= 0}) then {
    (round _configuredDanger) max 0 min 10
} else {
    if (_isWanted) then {
        round (random [5, 7.5, 10])
    } else {
        round (random [1, 2.5, 10])
    }
};

private _knowsWantedStatus = if (_isWanted) then {
    random 1 < 0.75
} else {
    false
};
private _purpose = if (_knowsWantedStatus) then {
    "unclear"
} else {
    selectRandom ["home", "work"]
};

_profile = createHashMapFromArray [
    ["isWanted", _isWanted],
    ["knowsWantedStatus", _knowsWantedStatus],
    ["dangerous", _dangerous],
    ["purpose", _purpose],
    ["profileCreated", true]
];
_unit setVariable [QGVAR(civilianProfile), _profile];

_profile
