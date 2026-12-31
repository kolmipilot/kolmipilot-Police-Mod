#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Recreates a saved scene at a spawn point, rotated to the direction of the point.
 *
 * Arguments:
 * 0: Spawn point <HASHMAP>
 * 1: Custom mission template <HASHMAP>
 *
 * Return Value:
 * Spawn result, empty on failure <HASHMAP>
 *
 * Public: No
 */

params ["_spawnPoint", "_template"];
private _origin = _spawnPoint getOrDefault ["pos", [0, 0, 0]];
private _baseDirection = _spawnPoint getOrDefault ["dir", 0];

private _clearRadius = _template get "clearRadius";
if (_clearRadius > 0 && {(_origin nearEntities [["CAManBase", "LandVehicle", "Air", "Ship"], _clearRadius]) isNotEqualTo []}) exitWith { createHashMap };

private _fnc_position = {
    params ["_offset"];
    _offset params ["_x0", "_y0", "_z0"];
    [
        (_origin select 0) + _x0 * cos _rotation + _y0 * sin _rotation,
        (_origin select 1) - _x0 * sin _rotation + _y0 * cos _rotation,
        _z0
    ]
};
// Offsets were saved in world axes, so they are rotated by the difference between both directions.
private _rotation = _baseDirection - (_template getOrDefault ["direction", 0]);

private _vehicles = (_template get "vehicles") apply {
    _x params ["_className", "_placement", "_customization", "_cargo", "_fuel", "_damage", "_lock"];
    private _position = [_placement select 0] call _fnc_position;
    private _vehicle = createVehicle [_className, _position, [], 0, "CAN_COLLIDE"];
    if (!isNull _vehicle) then {
        _vehicle setDir (_baseDirection + (_placement select 1));
        _vehicle setPosATL (_position vectorAdd [0, 0, 0.1]);
        [_vehicle, _customization select 0, _customization select 1, true] call BIS_fnc_initVehicle;
        [_vehicle, _cargo] call FUNC(setVehicleCargoServer);
        _vehicle setFuel _fuel;
        _vehicle setDamage _damage;
        _vehicle lock _lock;
    };
    _vehicle
};

private _groups = (_template get "groups") apply {
    _x params ["_side", "", "_behaviour", "_combatMode", "_speed", "_formation"];
    private _group = createGroup [_side, true];
    _group setCombatMode _combatMode;
    _group setSpeedMode _speed;
    _group setFormation _formation;
    _group
};

private _people = (_template get "people") apply {
    _x params ["_className", "_placement", "_loadout", "_identity", "_skill", "_stance", "_groupIndex", "_vehicleIndex", "_seat", "_config"];
    private _unit = [
        _className,
        [_placement select 0] call _fnc_position,
        _baseDirection + (_placement select 1),
        _groups param [_groupIndex, grpNull]
    ] call FUNC(createUnitServer);
    if (!isNull _unit) then {
        _unit setUnitLoadout _loadout;
        _unit setSkill _skill;
        _unit setUnitPos _stance;
        private _jipId = [QGVAR(applyIdentity), [_unit] + _identity] call CBA_fnc_globalEventJIP;
        [_jipId, _unit] call CBA_fnc_removeGlobalEventJIP;

        private _vehicle = _vehicles param [_vehicleIndex max -1, objNull];
        if (_vehicleIndex >= 0 && {!isNull _vehicle}) then {
            _seat params ["_role", "_cargoIndex", "_turretPath"];
            switch (true) do {
                case (toLower _role isEqualTo "driver"): { _unit moveInDriver _vehicle };
                case (_turretPath isNotEqualTo []): { _unit moveInTurret [_vehicle, _turretPath] };
                default { _unit moveInCargo [_vehicle, _cargoIndex] };
            };
        };

        _config params ["_status", "_wantedReason", "_danger", "_scenario"];
        [_unit, _danger] call EFUNC(database,setConfiguredPersonDanger);
        _unit setVariable [QEGVAR(interactions,scenario), _scenario];
        if (_status > 0) then {
            _unit setVariable [QEGVAR(database,personStatusValue), _status];
            [_unit, _status, _wantedReason] call EFUNC(database,registerConfiguredPerson);
        };
    };
    _unit
};

{
    _x params ["", "_leaderIndex", "_behaviour", "", "", "", "_waypoints"];
    private _group = _groups select _forEachIndex;
    private _leader = _people param [_leaderIndex, objNull];
    if (!isNull _leader) then { _group selectLeader _leader };
    _group setBehaviour _behaviour;
    {
        _x params ["_offset", "_type", "_wpBehaviour", "_wpCombatMode", "_wpSpeed", "_wpFormation", "_radius", "_timeout", "_statements", "_script"];
        private _waypoint = _group addWaypoint [[_offset] call _fnc_position, 0];
        _waypoint setWaypointType _type;
        _waypoint setWaypointBehaviour _wpBehaviour;
        _waypoint setWaypointCombatMode _wpCombatMode;
        _waypoint setWaypointSpeed _wpSpeed;
        _waypoint setWaypointFormation _wpFormation;
        _waypoint setWaypointCompletionRadius _radius;
        _waypoint setWaypointTimeout _timeout;
        _waypoint setWaypointStatements _statements;
        if (_script isNotEqualTo "") then { _waypoint setWaypointScript _script };
    } forEach _waypoints;
} forEach (_template get "groups");

{
    (_x select 7) params ["_isRegistered", "_plate", "_isWanted", "_wantedReason", "_notes", "_vehicleType"];
    private _vehicle = _vehicles select _forEachIndex;
    if (_isRegistered && {!isNull _vehicle}) then {
        private _ownerId = (driver _vehicle) getVariable [QEGVAR(database,personId), ""];
        private _arguments = [_vehicle, _plate, _ownerId, _isWanted, _wantedReason, _notes, _vehicleType];
        if !((_arguments call EFUNC(database,registerVehicleServer)) select 0) then {
            // The saved plate is in use by another copy of this scene.
            _arguments set [1, ""];
            _arguments call EFUNC(database,registerVehicleServer);
        };
    };
} forEach (_template get "vehicles");

private _props = (_template get "props") apply {
    _x params ["_className", "_placement"];
    private _position = [_placement select 0] call _fnc_position;
    private _prop = createVehicle [_className, _position, [], 0, "CAN_COLLIDE"];
    if (!isNull _prop) then {
        _prop setDir (_baseDirection + (_placement select 1));
        _prop setPosATL _position;
        if (_template get "alignProps" && {(_position select 2) < 0.3}) then {
            _prop setVectorUp surfaceNormal _position;
        };
    };
    _prop
};

private _objects = (_people + _vehicles + _props) select { !isNull _x };
if (_objects isEqualTo []) exitWith {
    [[], _groups] call FUNC(deleteEntitiesServer);
    createHashMap
};

createHashMapFromArray [
    ["objects", _objects],
    ["groups", _groups],
    ["pos", _origin],
    ["data", createHashMapFromArray [["people", _people], ["vehicles", _vehicles], ["props", _props]]]
]
