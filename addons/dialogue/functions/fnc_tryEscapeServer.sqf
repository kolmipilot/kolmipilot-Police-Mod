#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lets a guilty person run or attack under pressure.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 *
 * Return Value:
 * Person escaped or attacked <BOOL>
 *
 * Public: No
 */

params ["_session"];
private _profile = _session get "profile";
private _dangerous = _profile get "dangerous";
private _hasReason = (_profile get "category") isEqualTo "unregistered"
    || {(_profile get "category") isEqualTo "wanted" && {_profile get "knowsWantedStatus" || {"wanted" in (_session get "knownFacts")}}};
if (!_hasReason || _dangerous < 4) exitWith { false };
if (random 1 >= _dangerous * 0.03 * GVAR(escapeChance)) exitWith { false };

private _action = ["flee", "attack"] select (_dangerous >= 9 && {random 1 < 0.5});
[_session, _action, [LSTRING(Msg_RanAway), LSTRING(Msg_Attacks)] select (_action isEqualTo "attack")] call FUNC(escalateServer);
true
