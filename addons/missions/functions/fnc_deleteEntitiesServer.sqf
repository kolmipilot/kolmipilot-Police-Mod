#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Deletes objects and groups of a failed spawn, with their database records.
 *
 * Arguments:
 * 0: Objects <ARRAY>
 * 1: Groups <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_objects", [], [[]]], ["_groups", [], [[]]]];
{
    if (!isNull _x) then {
        private _personId = _x getVariable [QEGVAR(database,personId), ""];
        private _vehicleId = _x getVariable [QEGVAR(database,vehicleId), ""];
        if (_vehicleId isNotEqualTo "") then { ["vehicles", _vehicleId] call EFUNC(database,deleteRecordServer) };
        if (_personId isNotEqualTo "") then { ["persons", _personId] call EFUNC(database,deleteRecordServer) };
        deleteVehicle _x;
    };
} forEach _objects;
{ if (!isNull _x) then { deleteGroup _x } } forEach _groups;
