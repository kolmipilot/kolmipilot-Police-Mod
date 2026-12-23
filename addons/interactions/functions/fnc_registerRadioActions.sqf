#include "..\script_component.hpp"
/*
 * Description: Adds radio checks to civilian NPCs and vehicles.
 */

{
    _x params ["_type", "_checkLabel"];
    private _checkAction = [
        QGVAR(checkRadioDocument) + "_" + _type,
        _checkLabel,
        "",
        {
            params ["_target", "_player", "_params"];
            [_player, _target, _params select 0] call FUNC(checkRadioDocument);
        },
        {
            params ["_target", "_player", "_params"];
            [_player, _target, _params select 0] call FUNC(canRadioCheck)
        },
        {},
        [_type]
    ] call ace_interact_menu_fnc_createAction;
    [
        "CAManBase", 0, ["ACE_MainActions"], _checkAction, true
    ] call ace_interact_menu_fnc_addActionToClass;
} forEach [
    ["id", LLSTRING(Radio_CheckId)],
    ["license", LLSTRING(Radio_CheckLicense)]
];

private _vehicleAction = [
    QGVAR(checkRadioVehicle),
    LLSTRING(Radio_CheckVehicle),
    "",
    {
        params ["_target", "_player"];
        [_player, _target] call FUNC(checkRadioVehicle);
    },
    {
        params ["_target", "_player"];
        [_player, _target] call FUNC(canRadioCheckVehicle)
    },
    {},
    [],
    [0, 0, 0],
    12
] call ace_interact_menu_fnc_createAction;
{
    [_x, 0, ["ACE_MainActions"], _vehicleAction, true] call ace_interact_menu_fnc_addActionToClass;
} forEach ["LandVehicle", "Air", "Ship"];
