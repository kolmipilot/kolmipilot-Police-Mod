#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Saves the synchronized scene as a mission template and removes the originals.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized units <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_units", [], [[]]],
    ["_activated", true, [true]]
];
if (!isServer || {isNull _logic} || {!_activated}) exitWith {};

// Collect whole groups and vehicle crews of the synchronized objects.
private _entities = [];
{
    if (!(_x isKindOf "Logic") && {!(_x isKindOf "EmptyDetector")}) then {
        private _members = [_x];
        if (_x isKindOf "CAManBase") then { _members = units _x };
        _members append crew _x;
        { _entities pushBackUnique _x } forEach _members;
    };
} forEach synchronizedObjects _logic;
{
    if (!isNull objectParent _x) then { _entities pushBackUnique objectParent _x };
} forEach +_entities;
_entities = _entities select { !isPlayer _x && {!(_x in playableUnits)} };
if (_entities isEqualTo []) exitWith {
    ["Custom mission module has no synchronized units, vehicles or props"] call FUNC(log);
};
{ _x hideObjectGlobal true } forEach _entities;

// Eden attributes and database registration must finish before the scene is saved.
[{
    !isNil QEGVAR(database,tables) && {CBA_missionTime > 0}
}, {
    [{
        _this call FUNC(captureTemplateServer);
    }, _this, 1] call CBA_fnc_waitAndExecute;
}, [_logic, _entities]] call CBA_fnc_waitUntilAndExecute;
