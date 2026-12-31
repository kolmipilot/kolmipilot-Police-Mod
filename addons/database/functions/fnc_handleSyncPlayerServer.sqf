#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Refreshes the stored identity of a player who joined.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Player unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_player", objNull, [objNull]]
];
if !([_senderOwner, _player] call EFUNC(common,isValidSender)) exitWith {};

private _uid = getPlayerUID _player;
private _name = name _player;
if (_uid isEqualTo "") exitWith {};

_player setVariable [QGVAR(cachedIdentityName), _name, true];
_player setVariable [QGVAR(cachedIdentityUid), _uid];

private _personId = _player getVariable [QGVAR(personId), ""];
if (_personId isEqualTo "") exitWith {};

private _identity = [_player] call FUNC(createPersonFromUnit);
private _changes = createHashMapFromArray (["isPlayer", "uid", "firstName", "lastName", "fullName", "face", "speaker", "netId"] apply {
    [_x, _identity get _x]
});
["persons", _personId, _changes] call FUNC(patchRecordServer);
