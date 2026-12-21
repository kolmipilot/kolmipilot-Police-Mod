#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers an Eden-configured prison destination area on the server.
 *
 * Public: No
 */

params [
    ["_mode", "", [""]],
    ["_input", [], [[]]]
];
if (_mode isNotEqualTo "init") exitWith {};

_input params [
    ["_logic", objNull, [objNull]],
    ["_activated", true, [true]],
    ["_isCuratorPlaced", false, [true]]
];
if (!_activated || {_isCuratorPlaced} || {!isServer} || {isNull _logic}) exitWith {};

private _width = _logic getVariable ["Width", 3];
private _depth = _logic getVariable ["Depth", 3];
private _height = _logic getVariable ["Height", 2];
if (
    !(_width isEqualType 0)
    || {!(_depth isEqualType 0)}
    || {!(_height isEqualType 0)}
    || {_width <= 0}
    || {_depth <= 0}
    || {_height <= 0}
    || {_width > 100}
    || {_depth > 100}
    || {_height > 20}
) exitWith {
    diag_log format ["[kolmip] Ignoring prison area module with invalid dimensions: %1 x %2 x %3.", _width, _depth, _height];
};

private _areas = missionNamespace getVariable [QGVAR(prisonAreas), []];
_areas pushBack createHashMapFromArray [
    ["position", getPosATL _logic],
    ["width", _width],
    ["depth", _depth],
    ["height", _height]
];
missionNamespace setVariable [QGVAR(prisonAreas), _areas];
