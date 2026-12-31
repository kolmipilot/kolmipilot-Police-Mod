#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Ends a conversation with an escape or an attack.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: Action: "flee" or "attack" <STRING>
 * 2: Message key for the officer <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_session", "_action", "_message"];
private _state = if (_action isEqualTo "attack") then {
    "hostile_escalation"
} else {
    ["flight", "pre_dialogue_flight"] select ((_session get "state") isEqualTo "pre_dialogue_check")
};
[_session, _state] call FUNC(setStateServer);
[_action, _session get "person", _session get "officer"] call EFUNC(interactions,performActionServer);
[_session, _message] call FUNC(endSessionServer);
