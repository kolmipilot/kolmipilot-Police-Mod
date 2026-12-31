#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Shows a spoken line above a person for a few seconds.
 *
 * Arguments:
 * 0: Person <OBJECT>
 * 1: Stringtable key <STRING>
 * 2: Arguments <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_person", "_key", ["_arguments", []]];
if (!GVAR(showOverheadText) || {isNull _person}) exitWith {};

GVAR(overheadTexts) = GVAR(overheadTexts) select { (_x select 0) isNotEqualTo _person };
GVAR(overheadTexts) pushBack [_person, [_key, _arguments] call FUNC(formatLine), diag_tickTime + OVERHEAD_TIME];

// The draw handler exists only while something is shown.
if (isNil QGVAR(drawHandler)) then {
    GVAR(drawHandler) = addMissionEventHandler ["Draw3D", {
        GVAR(overheadTexts) = GVAR(overheadTexts) select { !isNull (_x select 0) && {diag_tickTime < (_x select 2)} };
        if (GVAR(overheadTexts) isEqualTo []) exitWith {
            removeMissionEventHandler ["Draw3D", _thisEventHandler];
            GVAR(drawHandler) = nil;
        };
        {
            _x params ["_person", "_text"];
            private _position = (_person modelToWorldVisual (_person selectionPosition "head")) vectorAdd [0, 0, 0.45];
            drawIcon3D ["", [1, 1, 1, 1], _position, 0, 0, 0, _text, 2, 0.032, "RobotoCondensed", "center"];
        } forEach GVAR(overheadTexts);
    }];
};
