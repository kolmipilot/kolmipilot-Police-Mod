#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Tells the person that they are under arrest. The person surrenders, runs or attacks.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_session"];
private _profile = _session get "profile";
private _person = _session get "person";

// People notice when somebody is arrested without a reason.
if ((_profile get "category") isEqualTo "clean" && {!("suspicious" in (_session get "knownFacts"))}) then {
    [TRUST_WRONG_ARREST] call FUNC(changeTrustServer);
};
private _cooperates = (_profile get "stress") < 30 && {(_profile get "compliance") >= 60};
private _action = if (_cooperates) then { "surrender" } else { [_person] call EFUNC(interactions,decideArrestServer) };
if (_action isNotEqualTo "surrender") exitWith {
    [_session, _action, [LSTRING(Msg_RanAway), LSTRING(Msg_Attacks)] select (_action isEqualTo "attack")] call FUNC(escalateServer);
};
[_session, "compliant"] call FUNC(setStateServer);
["surrender", _person, _session get "officer"] call EFUNC(interactions,performActionServer);
[_session, LSTRING(Msg_Surrendered)] call FUNC(endSessionServer);
