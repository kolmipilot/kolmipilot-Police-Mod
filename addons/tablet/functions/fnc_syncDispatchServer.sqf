#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Sends incidents visible to police, EMS, or dispatchers and the assignable roster.
 *
 * Arguments:
 * 0: Requesting unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {
    TRACE_1("Dispatch sync rejected for invalid unit: %1",_unit);
};

private _isPolice = [_unit] call EFUNC(common,isPolice);
private _isEMS = [_unit] call EFUNC(common,isEMS);
private _isDispatcher = [_unit] call EFUNC(database,isDispatcher);
if (!_isPolice && {!_isEMS} && {!_isDispatcher}) exitWith {
    TRACE_1("Dispatch sync rejected by role check: %1",_unit);
};
TRACE_4("Building dispatch snapshot: unit=%1 police=%2 ems=%3 dispatcher=%4",_unit,_isPolice,_isEMS,_isDispatcher);

private _personsTable = ["persons"] call EFUNC(database,getTableServer);
private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
if (isNil "_personsTable" || {isNil "_incidentsTable"}) exitWith {
    diag_log "[kolmip] Dispatch sync failed: required database tables are not initialized.";
};

private _personId = _unit getVariable [QEGVAR(database,personId), ""];
private _incidents = [];
{
    private _incident = +_y;
    private _source = _incident getOrDefault ["source", ""];
    private _assigned = _incident getOrDefault ["assignedUnits", []];
    private _responders = _incident getOrDefault ["respondingUnits", []];
    private _assignedEMS = _incident getOrDefault ["assignedEMSUnits", []];
    private _respondingEMS = _incident getOrDefault ["respondingEMSUnits", []];
    private _visibleToPolice = _isPolice && {
        _source in ["dispatcher", "zeus"]
        || {GVAR(sharePoliceIncidents)}
        || {_personId in _assigned}
        || {_personId in _responders}
        || {(_incident getOrDefault ["createdBy", ""]) isEqualTo _personId}
    };
    private _visibleToEMS = _isEMS && {
        (_incident getOrDefault ["emsRequested", false])
        || {_personId in _assignedEMS}
        || {_personId in _respondingEMS}
    };
    private _visible = _isDispatcher || {_visibleToPolice} || {_visibleToEMS};
    if (_visible) then {
        _incidents pushBack _incident;
    };
} forEach (_incidentsTable get "records");

private _roster = [];
if (_isDispatcher || {_isPolice} || {_isEMS}) then {
    {
        private _record = _y;
        private _role = ["police", "ems"] select (_record getOrDefault ["isEMS", false]);
        private _isAssignableRole = _record getOrDefault ["isPolice", false]
            || {_record getOrDefault ["isEMS", false]};
        if (_isAssignableRole) then {
            private _policeUnit = objectFromNetId (_record getOrDefault ["netId", ""]);
            if (
                !isNull _policeUnit
                && {isPlayer _policeUnit}
                && {alive _policeUnit}
                && {if (_role isEqualTo "ems") then {[_policeUnit] call EFUNC(common,isEMS)} else {[_policeUnit] call EFUNC(common,isPolice)}}
            ) then {
                _roster pushBack createHashMapFromArray [
                    ["id", _record getOrDefault ["id", ""]],
                    ["name", _record getOrDefault ["fullName", name _policeUnit]],
                    ["role", _role]
                ];
            };
        };
    } forEach (_personsTable get "records");
};

TRACE_3("Sending dispatch snapshot: unit=%1 incidents=%2 roster=%3",_unit,count _incidents,count _roster);
[QGVAR(dispatchSync), [_incidents, _roster], _unit] call CBA_fnc_targetEvent;
