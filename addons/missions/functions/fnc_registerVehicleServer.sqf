#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Registers a mission vehicle in the police database under a new plate.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Owner person ID <STRING>
 * 2: Wanted reason; empty when not wanted <STRING>
 *
 * Return Value:
 * Vehicle ID, empty on failure <STRING>
 *
 * Public: No
 */

params ["_vehicle", ["_ownerId", "", [""]], ["_wantedReason", "", [""]]];

// Engine plates can repeat, so the plate is created here and checked by the database.
// Numbers from a million up are written as 1e+006, which is not a valid plate.
private _vehicleId = "";
for "_attempt" from 1 to 5 do {
    private _plate = format ["K-%1", floor (random 1000000)];
    private _result = [
        _vehicle, _plate, _ownerId, _wantedReason isNotEqualTo "", _wantedReason, "", "civilian"
    ] call EFUNC(database,registerVehicleServer);
    if (_result select 0) exitWith {
        _vehicleId = _result select 1;
        _vehicle setPlateNumber _plate;
    };
};
_vehicleId
