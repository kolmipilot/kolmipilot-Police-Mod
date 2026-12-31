#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Deletes a record by primary key from a server table.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record ID <STRING|NUMBER>
 *
 * Return Value:
 * Success <BOOL>
 *
 * Example:
 * private _deleted = ["persons", "P_1001"] call FUNC(deleteRecordServer);
 *
 * Public: Yes
 */

params [
    ["_tableName", "", [""]],
    ["_recordId", "", ["", 0]]
];

if (!isServer || _tableName isEqualTo "" || _recordId isEqualTo "") exitWith { false };

if (_tableName isEqualTo "vehicles") exitWith {
    [_recordId] call FUNC(deleteVehicleRecordServer)
};

private _table = [_tableName] call FUNC(getTableServer);
if (isNil "_table") exitWith { false };

if (_recordId isEqualType 0) then { _recordId = str _recordId };
private _records = _table get "records";
if !(_recordId in _records) exitWith { false };
private _record = _records get _recordId;

if (_tableName isEqualTo "persons") then {
    private _vehiclesTable = ["vehicles"] call FUNC(getTableServer);
    if (isNil "_vehiclesTable") exitWith {};
    private _vehicleRecords = _vehiclesTable get "records";
    {
        private _vehicleId = ["vehicles", "plate", _x] call FUNC(findRecordIdServer);
        private _vehicle = _vehicleRecords getOrDefault [_vehicleId, createHashMap];
        if ((_vehicle getOrDefault ["ownerId", ""]) isEqualTo _recordId) then {
            private _previous = +_vehicle;
            _vehicle set ["ownerId", ""];
            _vehicle set ["ownerName", ""];
            [_vehiclesTable, _vehicleId, _previous, _vehicle] call FUNC(updateIndexServer);
            ["vehicles", _vehicleId, "save"] call FUNC(notifyChangeServer);
        };
    } forEach (_record getOrDefault ["vehicles", []]);
};

_records deleteAt _recordId;
[_table, _recordId, _record, createHashMap] call FUNC(updateIndexServer);

if (GVAR(debug)) then {
    [format ["deleteRecordServer: Record '%1' deleted from '%2'", _recordId, _tableName]] call FUNC(log);
};
true
