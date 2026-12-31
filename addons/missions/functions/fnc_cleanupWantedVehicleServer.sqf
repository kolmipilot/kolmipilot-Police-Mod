#include "..\script_component.hpp"
/*
 * Description: Leave the vehicle in the world if a player is using it at cleanup.
 */
params ["_missionId", "_mission"];
private _objects = _mission getOrDefault ["objects", []];
{
    if (!isNull _x && {!(_x isKindOf "CAManBase")} && {(crew _x) findIf {isPlayer _x} >= 0}) then {
        _x setVariable [QGVAR(missionId), nil];
        _objects = _objects - [_x];
    };
} forEach _objects;
_mission set ["objects", _objects];
