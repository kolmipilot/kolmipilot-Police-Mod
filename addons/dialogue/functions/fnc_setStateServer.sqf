#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Changes the conversation state when the transition is allowed.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: New state <STRING>
 *
 * Return Value:
 * State changed <BOOL>
 *
 * Public: No
 */

params ["_session", "_newState"];
private _oldState = _session get "state";
if (_oldState isEqualTo _newState) exitWith { true };
if !(_newState in (GVAR(transitions) getOrDefault [_oldState, []])) exitWith {
    diag_log format ["[kolmip] Dialogue transition %1 -> %2 is not allowed.", _oldState, _newState];
    false
};
_session set ["previousState", _oldState];
_session set ["state", _newState];
true
