#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Creates and registers a standard police ACE action for an AI person.
 *
 * Arguments:
 * 0: Action name <STRING>
 * 1: Action label <STRING>
 * 2: Interaction type <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_actionName", "", [""]],
    ["_actionLabel", "", [""]],
    ["_interactionType", "", [""]]
];
if (_actionName isEqualTo "" || {_actionLabel isEqualTo ""} || {!(_interactionType in ["id", "license", "purpose"])}) exitWith {};

private _action = [
    _actionName,
    _actionLabel,
    "",
    {
        params ["_target", "_player", "_params"];
        [_target, _params select 0] call FUNC(interactWithPerson);
    },
    {
        params ["_target", "_player"];
        (_target isKindOf "CAManBase")
            && {!isPlayer _target}
            && {_target isNotEqualTo _player}
            && {[_player] call FUNC(canUsePoliceActions)}
    },
    {},
    [_interactionType]
] call ace_interact_menu_fnc_createAction;

["CAManBase", 0, ["ACE_MainActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
