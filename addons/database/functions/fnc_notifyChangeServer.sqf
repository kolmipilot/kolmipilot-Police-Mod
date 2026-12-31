#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Queues a record change and sends it, merged with others, to clients with an open tablet.
 *
 * Arguments:
 * 0: Table name <STRING>
 * 1: Record ID <STRING>
 * 2: Action: "save" or "delete" <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_tableName", "", [""]],
    ["_recordId", "", [""]],
    ["_action", "save", [""]]
];
if (!isServer || _recordId isEqualTo "") exitWith {};

[QGVAR(recordChangedServer), [_tableName, _recordId, _action]] call CBA_fnc_localEvent;

// Incidents have their own synchronization.
if (_tableName isEqualTo "incidents") exitWith {};
if (isNil QGVAR(subscribers) || {count GVAR(subscribers) == 0}) exitWith {};

private _flushQueued = count GVAR(pendingChanges) > 0;
GVAR(pendingChanges) set [[_tableName, _recordId], _action];
if (_flushQueued) exitWith {};

[{
    private _changes = [];
    { _changes pushBack [_x select 0, _x select 1, _y] } forEach GVAR(pendingChanges);
    GVAR(pendingChanges) = createHashMap;

    private _staleOwners = [];
    {
        if (isNull _y || {!([_y] call EFUNC(common,isPolice)) && GVAR(requirePoliceAuth)}) then {
            _staleOwners pushBack _x;
        } else {
            [QGVAR(recordsChanged), [_changes], _x] call CBA_fnc_ownerEvent;
        };
    } forEach GVAR(subscribers);
    { GVAR(subscribers) deleteAt _x } forEach _staleOwners;
}, [], CHANGE_FLUSH_DELAY] call CBA_fnc_waitAndExecute;
