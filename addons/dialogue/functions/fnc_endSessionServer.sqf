#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Ends a conversation. Facts and answers stay stored for the next one.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: Message key for the officer <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_session", ["_message", ""]];
if !(_session getOrDefault ["active", false]) exitWith {};
_session set ["active", false];
// The next conversation starts from here.
_session set ["resumeState", _session get "state"];
[_session, "ended"] call FUNC(setStateServer);
GVAR(sessions) deleteAt (_session get "id");
private _person = _session get "person";
if (!isNull _person) then {
    [QGVAR(faceOfficer), [_person, objNull], _person] call CBA_fnc_targetEvent;
};
private _officer = _session get "officer";
if (!isNull _officer) then {
    [QGVAR(closed), [_session get "id", _message], _officer] call CBA_fnc_targetEvent;
};
