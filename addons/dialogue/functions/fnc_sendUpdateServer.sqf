#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Stores new lines and sends them with the current choices.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: New lines [speaker, key, arguments] <ARRAY>
 * 2: Send the whole history <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_session", "_lines", ["_isFull", false]];
private _officer = _session get "officer";
private _person = _session get "person";
private _history = _session get "history";
_history append _lines;
if (count _history > 40) then { _history deleteRange [0, count _history - 40] };

[QGVAR(update), [
    _session get "id",
    _person,
    (_session get "knownFacts") getOrDefault ["name", ""],
    GVAR(statusKeys) getOrDefault [_session get "state", LSTRING(Status_Talking)],
    [_lines, _history] select _isFull,
    [_session] call FUNC(getChoicesServer),
    _isFull,
    [-1, round GVAR(trust)] select GVAR(enableTrust)
], _officer] call CBA_fnc_targetEvent;

// People nearby see what the person said.
private _spoken = _lines select { (_x select 0) == SPEAKER_PERSON };
if (_spoken isEqualTo []) exitWith {};
private _listeners = allPlayers select { _x distance _person < SESSION_DISTANCE };
if (_listeners isEqualTo []) then { _listeners = [_officer] };
(_spoken select -1) params ["", "_key", ["_arguments", []]];
[QGVAR(overhead), [_person, _key, _arguments], _listeners] call CBA_fnc_targetEvent;
