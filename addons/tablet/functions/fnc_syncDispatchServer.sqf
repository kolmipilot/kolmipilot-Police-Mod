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

params [
    ["_unit", objNull, [objNull]],
    ["_includeAll", false, [false]]
];
if (!isServer || {isNull _unit} || {!isPlayer _unit && isMultiplayer}) exitWith {
    TRACE_1("Dispatch sync rejected for invalid unit: %1",_unit);
};

private _isPolice = [_unit] call EFUNC(common,isPolice);
private _isEMS = [_unit] call EFUNC(common,isEMS);
private _isDispatcher = [_unit] call EFUNC(database,isDispatcher);
if (!_isPolice && {!_isEMS} && {!_isDispatcher}) exitWith {
    TRACE_1("Dispatch sync rejected by role check: %1",_unit);
};

private _incidentsTable = ["incidents"] call EFUNC(database,getTableServer);
if (isNil "_incidentsTable") exitWith {
    diag_log "[kolmip] Dispatch sync failed: required database tables are not initialized.";
};

private _owner = [_unit] call EFUNC(common,getOwner);
private _incidents = [];
private _completed = [];
{
    if ([_unit, _y] call FUNC(canViewIncident)) then {
        if ((_y getOrDefault ["status", ""]) isEqualTo "Completed") then {
            _completed pushBack _y;
        } else {
            _incidents pushBack _y;
        };
    };
} forEach (_incidentsTable get "records");

// Old completed incidents are sent only on request.
private _hasOlder = !_includeAll && {count _completed > MAX_COMPLETED_INCIDENTS};
if (_hasOlder) then {
    _completed = _completed apply { [parseNumber ((_x get "id") select [4]), _x] };
    _completed = [_completed, [], { _x select 0 }, "DESCEND"] call BIS_fnc_sortBy;
    _completed = (_completed select [0, MAX_COMPLETED_INCIDENTS]) apply { _x select 1 };
};
_incidents append _completed;

// Later updates for these incidents carry only the changed fields.
{
    [_x, [_owner]] call FUNC(markDispatchKnownServer);
} forEach _incidents;

private _roster = [];
{
    _x params ["_units", "_role"];
    {
        private _personId = _x getVariable [QEGVAR(database,personId), ""];
        if (alive _x && {isPlayer _x} && {_personId isNotEqualTo ""}) then {
            _roster pushBack createHashMapFromArray [
                ["id", _personId],
                ["name", name _x],
                ["role", _role]
            ];
        };
    } forEach _units;
} forEach [
    [missionNamespace getVariable [QEGVAR(common,policeUnits), []], "police"],
    [missionNamespace getVariable [QEGVAR(common,emsUnits), []], "ems"]
];

[QGVAR(dispatchSync), [_incidents, _roster, _hasOlder], _unit] call CBA_fnc_targetEvent;
