#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers a police ACE action for a person.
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
if (_actionName isEqualTo "" || _actionLabel isEqualTo "" || {!(_interactionType in ["id", "license", "purpose"])}) exitWith {};

private _action = [
    _actionName,
    _actionLabel,
    "",
    {
        params ["_target", "_player", "_params"];
        private _interaction = _params select 0;
        if (
            _interaction in ["id", "license"]
            && {[_player, _target] call FUNC(canRadioCheck)}
        ) then {
            private _requests = (_player getVariable [QGVAR(requestedDocuments), []]) select {
                !isNull (_x select 0)
            };
            _requests pushBackUnique [_target, _interaction];
            _player setVariable [QGVAR(requestedDocuments), _requests];
        };
        [_target, _interaction] call FUNC(interactWithPerson);
    },
    {
        params ["_target", "_player", "_params"];
        private _interaction = _params select 0;
        private _incapacitated = !alive _target
            || {lifeState _target isEqualTo "INCAPACITATED"}
            || {_target getVariable ["ace_isUnconscious", false]};
        (_target isKindOf "CAManBase")
            && {!(_target isKindOf "Animal")}
            && _target isNotEqualTo _player
            && {if (_interaction isEqualTo "id") then {
                !isPlayer _target || {_incapacitated}
            } else {
                !isPlayer _target && {!_incapacitated}
            }}
            && {[_player] call FUNC(canUsePoliceActions)}
    },
    {},
    [_interactionType]
] call ace_interact_menu_fnc_createAction;

["CAManBase", 0, ["ACE_MainActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
