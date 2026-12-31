#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds the tow and release actions to vehicles.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _towAction = [
    QGVAR(tow),
    LLSTRING(Action_Tow),
    "",
    {},
    {
        params ["_target", "_player"];
        [_player, _target] call FUNC(canTow)
    },
    {
        params ["_target"];
        GVAR(reasons) apply {
            _x params ["_reasonId", "_text"];
            [[
                format ["%1_%2", QGVAR(tow), _reasonId],
                localize _text,
                "",
                {
                    params ["_target", "", "_reasonId"];
                    [_target, _reasonId] call FUNC(requestTow);
                },
                { true },
                {},
                _reasonId
            ] call ace_interact_menu_fnc_createAction, [], _target]
        }
    }
] call ace_interact_menu_fnc_createAction;

private _releaseAction = [
    QGVAR(release),
    LLSTRING(Action_Release),
    "",
    {
        params ["_target", "_player"];
        [QGVAR(release), [_player, _target]] call EFUNC(common,sendServerRequest);
    },
    {
        params ["_target", "_player"];
        (_target getVariable [QGVAR(isTowed), false]) && {[_player] call EFUNC(interactions,canUsePoliceActions)}
    }
] call ace_interact_menu_fnc_createAction;

{
    [_x, 0, ["ACE_MainActions"], _towAction, true] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _releaseAction, true] call ace_interact_menu_fnc_addActionToClass;
} forEach ["LandVehicle", "Air", "Ship"];
