#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Sets how a mission person reacts to the police and what they can be asked about.
 *
 * Arguments:
 * 0: Person <OBJECT>
 * 1: Danger level 0-10 <NUMBER>
 * 2: Dialogue scenario <STRING>
 * 3: Has committed an offence that is not in the database <BOOL>
 * 4: Wanted reason; empty when not wanted <STRING>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Public: No
 */

params [
    ["_unit", objNull, [objNull]],
    ["_danger", 0, [0]],
    ["_scenario", "", [""]],
    ["_isOffender", false, [false]],
    ["_wantedReason", "", [""]]
];
[_unit, _danger] call EFUNC(database,setConfiguredPersonDanger);
_unit setVariable [QEGVAR(interactions,scenario), _scenario];
_unit setVariable [QEGVAR(interactions,isOffender), _isOffender];

if (_wantedReason isEqualTo "") exitWith { true };
[_unit, 2, _wantedReason] call EFUNC(database,registerConfiguredPerson)
