#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Replaces one locally cached dispatch record with a server update.
 *
 * Arguments:
 * 0: Incident ID <STRING>
 * 1: Full incident or only its changed fields <HASHMAP>
 * 2: Full incident <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_incidentId", "", [""]],
    ["_data", createHashMap, [createHashMap]],
    ["_isFull", false, [false]]
];
if (!hasInterface || _incidentId isEqualTo "") exitWith {};

private _index = GVAR(dispatchIncidents) findIf {(_x getOrDefault ["id", ""]) isEqualTo _incidentId};
if (_index < 0 && !_isFull) exitWith {
    // The base incident is missing, so the changed fields cannot be applied.
    [] call FUNC(requestDispatchSync);
};

[_data] call FUNC(localizeIncident);
private _incident = _data;
if (_index < 0) then {
    GVAR(dispatchIncidents) pushBack _incident;
} else {
    if (_isFull) then {
        GVAR(dispatchIncidents) set [_index, _incident];
    } else {
        _incident = GVAR(dispatchIncidents) select _index;
        _incident merge [_data, true];
    };
};

[_incident] call FUNC(updateDispatchMarker);
if (GVAR(currentTab) == 3) then {
    call FUNC(refreshDispatchView);
};
