#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates, updates or removes the local map marker of one incident.
 *
 * Arguments:
 * 0: Incident <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_incident"];
if (!hasInterface) exitWith {};

private _incidentId = _incident getOrDefault ["id", ""];
private _status = _incident getOrDefault ["status", ""];
private _position = _incident getOrDefault ["position", []];
private _marker = GVAR(dispatchMarkers) getOrDefault [_incidentId, ""];

if (!(_status in ["Open", "In Progress"]) || {count _position < 2}) exitWith {
    if (_marker isNotEqualTo "") then {
        deleteMarkerLocal _marker;
        GVAR(dispatchMarkers) deleteAt _incidentId;
    };
};

if (_marker isEqualTo "") then {
    _marker = createMarkerLocal [format ["kolmip_dispatch_%1", _incidentId], [_position select 0, _position select 1]];
    _marker setMarkerShapeLocal "ICON";
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerSizeLocal [0.8, 0.8];
    GVAR(dispatchMarkers) set [_incidentId, _marker];
};
_marker setMarkerPosLocal [_position select 0, _position select 1];
_marker setMarkerColorLocal (["ColorOrange", "ColorRed"] select (_status isEqualTo "Open"));
_marker setMarkerTextLocal (_incident getOrDefault ["title", _incidentId]);
