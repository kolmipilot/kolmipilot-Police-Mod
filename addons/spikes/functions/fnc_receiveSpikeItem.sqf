#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds a picked up strip to the inventory, or puts it on the ground when there is no room.
 *
 * Arguments:
 * 0: Player unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (_unit canAdd QGVAR(spikeStrip)) then {
    _unit addItem QGVAR(spikeStrip);
} else {
    private _holder = createVehicle ["GroundWeaponHolder", getPosATL _unit, [], 0, "CAN_COLLIDE"];
    _holder addItemCargoGlobal [QGVAR(spikeStrip), 1];
};
