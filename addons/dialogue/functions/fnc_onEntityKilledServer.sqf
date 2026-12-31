#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lowers trust when a player kills an unarmed civilian.
 *
 * Arguments:
 * 0: Killed <OBJECT>
 * 1: Killer <OBJECT>
 * 2: Instigator <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_killed", "_killer", "_instigator"];
if (isNull _instigator) then { _instigator = _killer };
if (
    !(_killed isKindOf "CAManBase")
    || {isPlayer _killed}
    || {!isPlayer _instigator}
    || {_killed isEqualTo _instigator}
    || {!([_instigator] call EFUNC(common,isPolice))}
    || {getNumber (configOf _killed >> "side") != 3}
    || {weapons _killed isNotEqualTo []}
    || {_killed getVariable [QEGVAR(interactions,isOffender), false]}
    || {_killed getVariable [QEGVAR(interactions,escapeActive), false]}
    || {_killed getVariable [QEGVAR(database,isWanted), false]}
) exitWith {};
[TRUST_KILLED] call FUNC(changeTrustServer);
