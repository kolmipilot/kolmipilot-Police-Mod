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
    _person = ["persons", ["persons", "netId", netId _unit] call EFUNC(database,findRecordIdServer)] call EFUNC(database,getRecordServer);
};

private _isWanted = _person getOrDefault [
    "isWanted",
    _unit getVariable [QEGVAR(database,isWanted), false]
];
private _configuredDanger = _unit getVariable [QEGVAR(database,dangerLevel), -1];
private _dangerous = if (_configuredDanger isEqualType 0 && _configuredDanger >= 0) then {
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

private _isOffender = _unit getVariable [QGVAR(isOffender), false];
private _category = switch (true) do {
    case _isWanted: { "wanted" };
    // Offender without a database record. Only behaviour can reveal it.
    case (_isOffender || {_configuredDanger < 0 && {random 1 < 0.1}}): { "unregistered" };
    default { "clean" };
};
private _scenario = _unit getVariable [QGVAR(scenario), ""];
private _stress = 10 + random 20
    + ([0, 20] select (_category isEqualTo "unregistered" || _knowsWantedStatus))
    + ([0, 40] select ((_scenario select [0, 11]) isEqualTo "disturbance"));

_profile = createHashMapFromArray [
    ["category", _category],
    ["compliance", ((random [20, 75, 100]) - _dangerous * 2) max 5],
    ["stress", _stress],
    ["isWanted", _isWanted],
    ["knowsWantedStatus", _knowsWantedStatus],
    ["dangerous", _dangerous],
    ["purpose", _purpose],
    ["profileCreated", true]
];
_unit setVariable [QGVAR(civilianProfile), _profile];

_profile
