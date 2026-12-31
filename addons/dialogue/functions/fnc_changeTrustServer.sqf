#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Changes how much the local people trust the police.
 *
 * Arguments:
 * 0: Change <NUMBER>
 *
 * Return Value:
 * New trust 0-100 <NUMBER>
 *
 * Public: No
 */

params [["_change", 0, [0]]];
if (!GVAR(enableTrust)) exitWith { 50 };
private _trust = (GVAR(trust) + _change) max 0 min 100;
if (_trust != GVAR(trust)) then {
    GVAR(trust) = _trust;
    [QGVAR(trustChanged), [_trust, _change]] call CBA_fnc_localEvent;
};
_trust
