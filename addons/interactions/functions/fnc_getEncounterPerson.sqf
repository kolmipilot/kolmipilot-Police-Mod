#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Resolves an encounter target to its person unit or vehicle driver.
 *
 * Arguments:
 * 0: Person or vehicle target <OBJECT>
 *
 * Return Value:
 * Person unit, or objNull if the target has no person <OBJECT>
 *
 * Public: No
 */

params [["_target", objNull, [objNull]]];
if (isNull _target) exitWith { objNull };

if (_target isKindOf "CAManBase") then {
    _target
} else {
    driver _target
}
