#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Rebuilds the local map markers from the authorized incident snapshot.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!hasInterface) exitWith {};
private _oldMarkers = uiNamespace getVariable [QGVAR(dispatchMarkers), []];
{ deleteMarkerLocal _x } forEach _oldMarkers;

private _markers = [];
{
    private _incident = _x;
    private _status = _incident getOrDefault ["status", ""];
    if (_status in ["Open", "In Progress"]) then {
        private _incidentId = _incident getOrDefault ["id", ""];
        private _position = _incident getOrDefault ["position", []];
        if (_incidentId isNotEqualTo "" && {count _position >= 2}) then {
            private _markerName = format ["kolmip_dispatch_%1", _incidentId];
            createMarkerLocal [_markerName, [_position select 0, _position select 1]];
            _markerName setMarkerShapeLocal "ICON";
            _markerName setMarkerTypeLocal "mil_dot";
            _markerName setMarkerColorLocal (["ColorOrange", "ColorRed"] select (_status isEqualTo "Open"));
            _markerName setMarkerTextLocal (_incident getOrDefault ["title", _incidentId]);
            _markerName setMarkerSizeLocal [0.8, 0.8];
            _markers pushBack _markerName;
        };
    };
} forEach GVAR(dispatchIncidents);
uiNamespace setVariable [QGVAR(dispatchMarkers), _markers];
