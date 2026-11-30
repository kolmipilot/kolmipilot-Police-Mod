#include "..\script_component.hpp"

params [["_mode", "", [""]], ["_input", [], [[]]]];
if (_mode isNotEqualTo "init") exitWith {};
_input params [
    ["_logic", objNull, [objNull]],
    ["_activated", true, [true]],
    ["_isCuratorPlaced", false, [true]]
];
if (!_activated || {!_isCuratorPlaced} || {isNull _logic} || {!hasInterface} || {!local _logic}) exitWith {};

private _position = getPosATL _logic;
[
    {
        params ["_position"];
        private _vehicles = vehicles select {
            !isNull _x
            && {_x isKindOf "AllVehicles"}
            && {!(_x isKindOf "CAManBase")}
            && {_x distance2D _position <= 30}
        };
        // If no vehicle is close enough, let Zeus choose from the mission's vehicle list.
        if (_vehicles isEqualTo []) then {
            _vehicles = vehicles select {!isNull _x && {_x isKindOf "AllVehicles"} && {!(_x isKindOf "CAManBase")}};
        };
        private _distanceOrder = _vehicles apply {[round ((_x distance2D _position) * 100), netId _x]};
        _distanceOrder sort true;
        _vehicles = _distanceOrder apply {objectFromNetId (_x select 1)};
        TRACE_2("Zeus vehicle candidates found: count=%1 position=%2",count _vehicles,_position);
        uiNamespace setVariable [QGVAR(zeusVehicleCandidates), _vehicles];
        private _opened = createDialog QGVAR(zeusRegisterVehicleDialog);
        if (!_opened) exitWith {
            diag_log "[kolmip] Could not open the Zeus vehicle registration dialog.";
            hint localize LSTRING(Zeus_DialogOpenFailed);
        };
        call FUNC(openZeusVehicleDialog);
    },
    [_position]
] call CBA_fnc_execNextFrame;
