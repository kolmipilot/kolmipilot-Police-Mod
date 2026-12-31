#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates an officer's terminal request, spawns the selected template, and registers it to the officer.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Requesting player <OBJECT>
 * 2: Terminal object <OBJECT>
 * 3: Module logic <OBJECT>
 * 4: Vehicle template <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_player", objNull, [objNull]],
    ["_terminal", objNull, [objNull]],
    ["_logic", objNull, [objNull]],
    ["_template", objNull, [objNull]]
];
if (
    !isServer
    || {isNull _player}
    || {isNull _terminal}
    || {isNull _logic}
    || {isNull _template}
    || {!([_senderOwner, _player] call EFUNC(common,isValidSender))}
    || {!([_player] call EFUNC(common,isPolice))}
    || {_player distance _terminal > 5.5}
    || {!(_template isKindOf "Car")}
) exitWith {};

private _registry = missionNamespace getVariable [QGVAR(spawnerRegistry), createHashMap];
private _moduleData = _registry getOrDefault [netId _logic, []];
if (count _moduleData != 3) exitWith {};
_moduleData params ["_registeredLogic", "_templates", "_terminals"];
if (
    _registeredLogic isNotEqualTo _logic
    || {!(_terminal in _terminals)}
    || {!(_template in _templates)}
) exitWith {};

private _vehicle = [_logic, _template] call FUNC(spawnVehicleServer);
if (isNull _vehicle) exitWith {};

private _ownerId = _player getVariable [QEGVAR(database,personId), ""];
private _ownerRecord = if (_ownerId isEqualTo "") then {
    createHashMap
} else {
    ["persons", _ownerId] call EFUNC(database,getRecordServer)
};
private _ownerRegistered = true;
if (_ownerId isEqualTo "" || {count _ownerRecord == 0} || {!(_ownerRecord getOrDefault ["isPolice", false])}) then {
    _ownerRegistered = [_player, 3] call EFUNC(database,registerConfiguredPerson);
    _ownerId = _player getVariable [QEGVAR(database,personId), ""];
};
if (!_ownerRegistered || _ownerId isEqualTo "") exitWith {
    diag_log format ["[kolmip] Could not register vehicle spawner user %1 as the spawned vehicle owner.", name _player];
};

private _registration = [
    _vehicle,
    "",
    _ownerId,
    false,
    "",
    "Spawned by Police Mod vehicle spawner",
    "police"
] call EFUNC(database,registerVehicleServer);
if !(_registration select 0) then {
    diag_log format ["[kolmip] Could not register spawned vehicle %1 to police officer %2.", typeOf _vehicle, name _player];
};
