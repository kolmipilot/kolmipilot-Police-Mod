#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Presents only the checked vehicle's registration plate.
 *
 * Arguments:
 * 0: Vehicle record <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_record", createHashMap, [createHashMap]]];
if (count _record == 0) exitWith {
    [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_VehicleLoadFailed)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
};

[
    format ["%1: %2", LLSTRING(Vehicle_Plate), _record getOrDefault ["plate", LLSTRING(Unknown)]],
    3.3,
    player,
    12
] call ace_common_fnc_displayTextStructured;
