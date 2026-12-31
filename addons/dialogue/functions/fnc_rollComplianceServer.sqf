#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks if the person agrees to a request.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: Bonus <NUMBER>
 *
 * Return Value:
 * Agrees <BOOL>
 *
 * Public: No
 */

params ["_session", ["_bonus", 0]];
private _profile = _session get "profile";
random 100 < (_profile get "compliance") + _bonus - (_profile get "stress") * 0.3 + ([0, GVAR(trust) - 50] select GVAR(enableTrust)) * 0.4
