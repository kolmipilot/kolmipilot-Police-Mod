#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Raises or lowers the stress of a person.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 * 1: Change <NUMBER>
 *
 * Return Value:
 * New stress 0-100 <NUMBER>
 *
 * Public: No
 */

params ["_session", "_change"];
private _profile = _session get "profile";
private _stress = ((_profile get "stress") + _change) max 0 min 100;
_profile set ["stress", _stress];
_stress
