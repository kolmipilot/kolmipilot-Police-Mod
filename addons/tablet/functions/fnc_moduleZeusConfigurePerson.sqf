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
        private _persons = allUnits select {alive _x && {_x distance2D _position <= 30}};
        private _nearVehicles = vehicles select {
            !isNull _x
            && {_x isKindOf "AllVehicles"}
            && {!(_x isKindOf "CAManBase")}
            && {_x distance2D _position <= 30}
        };
        {
            {_persons pushBackUnique _x} forEach (crew _x);
        } forEach _nearVehicles;
        // When the placement is farther away, keep the dialog usable and list all mission units.
        if (_persons isEqualTo []) then {_persons = allUnits select {alive _x}};
        private _distanceOrder = _persons apply {[round ((_x distance2D _position) * 100), netId _x]};
        _distanceOrder sort true;
        _persons = _distanceOrder apply {objectFromNetId (_x select 1)};
        TRACE_2("Zeus person candidates found: count=%1 position=%2",count _persons,_position);
        uiNamespace setVariable [QGVAR(zeusPersonCandidates), _persons];
        private _opened = createDialog QGVAR(zeusRegisterPersonDialog);
        if (!_opened) exitWith {
            diag_log "[kolmip] Could not open the Zeus person registration dialog.";
            hint localize LSTRING(Zeus_DialogOpenFailed);
        };
        call FUNC(openZeusPersonDialog);
    },
    [_position]
] call CBA_fnc_execNextFrame;
