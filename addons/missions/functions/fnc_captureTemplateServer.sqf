#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Turns a synchronized Eden scene into template data and deletes the originals.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Units, vehicles and props <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_logic", "_entities"];
_entities = _entities select { !isNull _x };
if (isNull _logic || _entities isEqualTo []) exitWith {};

private _origin = getPosATL _logic;
private _baseDirection = getDir _logic;
private _fnc_placement = {
    params ["_object"];
    private _position = getPosATL _object;
    [
        [(_position select 0) - (_origin select 0), (_position select 1) - (_origin select 1), _position select 2],
        (getDir _object) - _baseDirection
    ]
};

private _people = _entities select { _x isKindOf "CAManBase" };
private _vehicles = _entities select { _x isKindOf "AllVehicles" && {!(_x isKindOf "CAManBase")} };
private _props = _entities - _people - _vehicles;
private _groups = [];
{ _groups pushBackUnique group _x } forEach _people;

private _vehicleData = _vehicles apply {
    private _record = ["vehicles", _x getVariable [QEGVAR(database,vehicleId), ""]] call EFUNC(database,getRecordServer);
    [
        typeOf _x,
        [_x] call _fnc_placement,
        [_x] call BIS_fnc_getVehicleCustomization,
        [getWeaponCargo _x, getMagazineCargo _x, getItemCargo _x, getBackpackCargo _x],
        fuel _x,
        damage _x,
        locked _x,
        // Records are not copied. Only the configuration is used to register a new one.
        [
            count _record > 0,
            _record getOrDefault ["plate", ""],
            _record getOrDefault ["isWanted", false],
            _record getOrDefault ["wantedReason", ""],
            _record getOrDefault ["notes", ""],
            _record getOrDefault ["vehicleType", "civilian"]
        ],
        _x getVariable [QGVAR(onSpawn), {}]
    ]
};

private _peopleData = _people apply {
    private _unit = _x;
    private _seat = [];
    private _vehicleIndex = _vehicles find objectParent _unit;
    if (_vehicleIndex >= 0) then {
        private _seats = fullCrew objectParent _unit;
        _seat = (_seats select (_seats findIf { (_x select 0) isEqualTo _unit })) select [1, 3];
    };
    [
        typeOf _unit,
        [_unit] call _fnc_placement,
        getUnitLoadout _unit,
        [face _unit, speaker _unit],
        skill _unit,
        unitPos _unit,
        _groups find group _unit,
        _vehicleIndex,
        _seat,
        [
            _unit getVariable [QEGVAR(database,personStatusValue), 0],
            _unit getVariable [QEGVAR(database,wantedReason), ""],
            _unit getVariable [QEGVAR(database,dangerLevel), -1],
            _unit getVariable [QEGVAR(interactions,scenario), ""]
        ],
        _unit getVariable [QGVAR(onSpawn), {}]
    ]
};

private _groupData = _groups apply {
    private _group = _x;
    private _waypoints = [];
    {
        // Waypoint 0 is only the start position of the group.
        if (_forEachIndex > 0) then {
            private _position = waypointPosition _x;
            _waypoints pushBack [
                [(_position select 0) - (_origin select 0), (_position select 1) - (_origin select 1), _position select 2],
                waypointType _x,
                waypointBehaviour _x,
                waypointCombatMode _x,
                waypointSpeed _x,
                waypointFormation _x,
                waypointCompletionRadius _x,
                waypointTimeout _x,
                waypointStatements _x,
                waypointScript _x
            ];
        };
    } forEach waypoints _group;
    [side _group, _people find leader _group, behaviour leader _group, combatMode _group, speedMode _group, formation _group, _waypoints]
};

private _propData = _props apply {
    [typeOf _x, [_x] call _fnc_placement, _x getVariable [QGVAR(onSpawn), {}]]
};

private _fnc_bool = {
    params ["_value"];
    if (_value isEqualType true) then { _value } else { _value > 0 }
};
private _categories = [];
{
    _x params ["_attribute", "_category"];
    if ([_logic getVariable [_attribute, false]] call _fnc_bool) then { _categories pushBack _category };
} forEach [
    ["Cat_Residential", "residential"],
    ["Cat_Slums", "slums"],
    ["Cat_Luxury", "luxury"],
    ["Cat_PublicInstitution", "public_institution"],
    ["Cat_Airport", "airport"],
    ["Cat_Port", "port"],
    ["Cat_Industrial", "industrial"],
    ["Cat_Road", "road"]
];
private _title = _logic getVariable ["MissionTitle", ""];
private _description = _logic getVariable ["MissionDescription", ""];
if (_title isEqualTo "") then { _title = LSTRING(Module_CustomMission_DisplayName) };

private _id = format ["custom_%1", count GVAR(customTemplates) + 1];
GVAR(customTemplates) set [_id, createHashMapFromArray [
    ["id", _id],
    ["source", "custom"],
    ["title", _title],
    ["description", _description],
    ["categories", _categories],
    ["weight", _logic getVariable ["Weight", 1]],
    ["cooldown", _logic getVariable ["MissionCooldown", 0]],
    ["autoDispatch", [_logic getVariable ["AutoDispatch", true]] call _fnc_bool],
    ["requiresRoad", [_logic getVariable ["CustomRequiresRoad", false]] call _fnc_bool],
    ["clearRadius", _logic getVariable ["ClearRadius", 0]],
    ["alignProps", [_logic getVariable ["AlignProps", true]] call _fnc_bool],
    ["onSpawnCode", compile (_logic getVariable ["OnSpawnCode", ""])],
    ["direction", _baseDirection],
    ["people", _peopleData],
    ["vehicles", _vehicleData],
    ["groups", _groupData],
    ["props", _propData],
    ["spawnFn", LINKFUNC(spawnCustomMissionServer)]
]];

// Units leave their vehicles before deletion, so no crew is left behind.
[_people + _vehicles + _props, _groups] call FUNC(deleteEntitiesServer);

if (["debug", false] call FUNC(getSettingServer)) then {
    [format ["Saved custom mission '%1' (people=%2, vehicles=%3, props=%4)", _id, count _peopleData, count _vehicleData, count _propData]] call FUNC(log);
};
