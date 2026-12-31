#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds the "Talk" action to people and to vehicle crews.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _personAction = [
    QGVAR(talk),
    LLSTRING(Action_Talk),
    "",
    {
        params ["_target"];
        [_target] call FUNC(requestStart);
    },
    {
        params ["_target", "_player"];
        [_player, _target] call FUNC(canTalk)
    }
] call ace_interact_menu_fnc_createAction;
["CAManBase", 0, ["ACE_MainActions"], _personAction, true] call ace_interact_menu_fnc_addActionToClass;

private _vehicleAction = [
    QGVAR(talkCrew),
    LLSTRING(Action_Talk),
    "",
    {},
    {
        params ["_target", "_player"];
        (crew _target) findIf { [_player, _x] call FUNC(canTalk) } != -1
    },
    {
        params ["_target", "_player"];
        private _actions = [];
        {
            if ([_player, _x] call FUNC(canTalk)) then {
                private _label = if (_x isEqualTo driver _target) then { LLSTRING(Action_Driver) } else { format [LLSTRING(Action_Passenger), _forEachIndex] };
                private _action = [
                    format ["%1_%2", QGVAR(talkCrew), _forEachIndex],
                    _label,
                    "",
                    {
                        params ["", "", "_person"];
                        [_person] call FUNC(requestStart);
                    },
                    { true },
                    {},
                    _x
                ] call ace_interact_menu_fnc_createAction;
                _actions pushBack [_action, [], _target];
            };
        } forEach crew _target;
        _actions
    }
] call ace_interact_menu_fnc_createAction;
{
    [_x, 0, ["ACE_MainActions"], _vehicleAction, true] call ace_interact_menu_fnc_addActionToClass;
} forEach ["LandVehicle", "Air", "Ship"];
