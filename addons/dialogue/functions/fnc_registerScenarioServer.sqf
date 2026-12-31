#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds or replaces scenario questions. Mission makers can use it for their own interventions.
 *
 * Arguments:
 * 0: Scenario ID <STRING>
 * 1: Questions [question, answers] with text or stringtable keys <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_id", "", [""]], ["_questions", [], [[]]]];
if (!isServer || _id isEqualTo "") exitWith {};
GVAR(scenarios) set [_id, _questions select [0, 3]];
