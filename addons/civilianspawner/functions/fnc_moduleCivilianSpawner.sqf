#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes a civilian spawner module on the server, extracts synced templates, and schedules initial spawns.
 *
 * Arguments:
 * 0: Module logic <OBJECT>
 * 1: Synchronized objects <ARRAY>
 * 2: Activated <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_logic", objNull, [objNull]],
    ["_synchronizedObjects", [], [[]]],
    ["_activated", false, [true]]
];
if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _civilianCount = (round (_logic getVariable ["CivilianCount", 10])) max 0;
private _vehicleCount = (round (_logic getVariable ["VehicleCount", 3])) max 0;
private _waypointCount = ((round (_logic getVariable ["WaypointCount", 3])) max 1) min 10;

private _rawSpawnInRange = _logic getVariable ["SpawnOnlyWhenPlayerInRange", false];
private _spawnOnlyInRange = if (_rawSpawnInRange isEqualType true) then {
    _rawSpawnInRange
} else {
    (_rawSpawnInRange isEqualType 0) && {_rawSpawnInRange > 0}
};
private _detectionExtender = (_logic getVariable ["PlayerDetectionRange", 250]) max 0;
private _minPlayerDist = (_logic getVariable ["MinPlayerSpawnDistance", 100]) max 0;

private _objectArea = _logic getVariable ["objectArea", []];
_objectArea params [
    ["_sizeA", 0, [0]],
    ["_sizeB", 0, [0]],
    ["_angle", 0, [0]],
    ["_isRectangle", false, [false]]
];
if (_sizeA <= 0) then {
    _sizeA = 100;
};
if (_sizeB <= 0) then {
    _sizeB = 100;
};

private _center = getPosATL _logic;
private _inAreaArray = [_center, _sizeA, _sizeB, _angle, _isRectangle];
private _detectionArea = [_center, _sizeA + _detectionExtender, _sizeB + _detectionExtender, _angle, _isRectangle];
private _randomPosArea = [_center, [_sizeA, _sizeB, _angle, _isRectangle]];

private _unitTemplates = [];
private _crewFallbackTemplates = [];
private _vehicleTemplates = [];
private _syncedPointLogics = [];
private _objectsToDelete = [];
private _groupsToCheck = [];

{
    if (!isNull _x) then {
        if (_x isKindOf "CAManBase") then {
            private _className = typeOf _x;
            _unitTemplates pushBack [
                _className,
                getUnitLoadout _x,
                getUnitLoadout (configFile >> "CfgVehicles" >> _className)
            ];
            _objectsToDelete pushBack _x;
            _groupsToCheck pushBackUnique (group _x);
        } else {
            if (_x isKindOf "LandVehicle" && {!(_x isKindOf "CAManBase")}) then {
                private _vehClass = typeOf _x;
                _vehicleTemplates pushBack [
                    _vehClass,
                    [_x] call BIS_fnc_getVehicleCustomization,
                    [
                        getWeaponCargo _x,
                        getMagazineCargo _x,
                        getItemCargo _x,
                        getBackpackCargo _x
                    ]
                ];

                {
                    if (!isNull _x && {_x isKindOf "CAManBase"}) then {
                        private _crewClass = typeOf _x;
                        _crewFallbackTemplates pushBack [
                            _crewClass,
                            getUnitLoadout _x,
                            getUnitLoadout (configFile >> "CfgVehicles" >> _crewClass)
                        ];
                        _objectsToDelete pushBack _x;
                        _groupsToCheck pushBackUnique (group _x);
                    };
                } forEach (crew _x);

                _objectsToDelete pushBack _x;
            } else {
                if (_x isKindOf QGVAR(moduleCivilianPoint)) then {
                    _syncedPointLogics pushBack _x;
                };
            };
        };
    };
} forEach _synchronizedObjects;

{
    if (!isNull _x) then {
        deleteVehicle _x;
    };
} forEach _objectsToDelete;

{
    if (!isNull _x && {units _x isEqualTo []}) then {
        deleteGroup _x;
    };
} forEach _groupsToCheck;

if (_civilianCount > 0 && {_unitTemplates isEqualTo []}) then {
    diag_log "[kolmip] Civilian spawner module has no synchronized civilian unit templates; foot civilians will not spawn.";
    _civilianCount = 0;
};
if (_vehicleCount > 0 && {_vehicleTemplates isEqualTo []}) then {
    diag_log "[kolmip] Civilian spawner module has no synchronized vehicle templates; vehicles will not spawn.";
    _vehicleCount = 0;
};
if (_civilianCount == 0 && {_vehicleCount == 0}) exitWith {};

private _driverTemplates = [_crewFallbackTemplates, _unitTemplates] select (_unitTemplates isNotEqualTo []);

private _maxRadius = sqrt (_sizeA * _sizeA + _sizeB * _sizeB);
private _roads = (_center nearRoads _maxRadius) select {(getPosATL _x) inArea _inAreaArray};

// Defer point resolution slightly so all Civilian Location Point modules finish initializing first.
[
    {
        params [
            "_logic",
            "_civilianCount",
            "_vehicleCount",
            "_waypointCount",
            "_spawnOnlyInRange",
            "_detectionArea",
            "_minPlayerDist",
            "_inAreaArray",
            "_randomPosArea",
            "_unitTemplates",
            "_driverTemplates",
            "_vehicleTemplates",
            "_syncedPointLogics",
            "_roads"
        ];
        if (isNull _logic) exitWith {};

        private _pointSource = if (_syncedPointLogics isNotEqualTo []) then {
            _syncedPointLogics select {!isNull _x}
        } else {
            private _allPoints = allMissionObjects QGVAR(moduleCivilianPoint);
            private _areaPoints = _allPoints select {(getPosATL _x) inArea _inAreaArray};
            [_allPoints, _areaPoints] select (_areaPoints isNotEqualTo [])
        };

        private _targetPoints = [];
        private _waypointPoints = [];
        {
            private _pointType = ((round (_x getVariable ["PointType", 2])) max 0) min 2;
            private _pos = getPosATL _x;
            if (_pointType in [0, 2]) then {
                _targetPoints pushBack _pos;
            };
            if (_pointType in [1, 2]) then {
                _waypointPoints pushBack _pos;
            };
        } forEach _pointSource;

        if (isNil QGVAR(spawners)) then {
            GVAR(spawners) = createHashMap;
        };

        private _spawnerId = netId _logic;
        if (_spawnerId isEqualTo "") then {
            _spawnerId = format ["spawner_%1", count GVAR(spawners)];
        };

        private _spawner = createHashMapFromArray [
            ["id", _spawnerId],
            ["logic", _logic],
            ["inArea", _inAreaArray],
            ["detectionArea", _detectionArea],
            ["randomArea", _randomPosArea],
            ["spawnOnlyInRange", _spawnOnlyInRange],
            ["minPlayerDist", _minPlayerDist],
            ["isActive", !_spawnOnlyInRange],
            ["activationEpoch", 0],
            ["civilianCount", _civilianCount],
            ["vehicleCount", _vehicleCount],
            ["waypointCount", _waypointCount],
            ["unitTemplates", _unitTemplates],
            ["driverTemplates", _driverTemplates],
            ["vehicleTemplates", _vehicleTemplates],
            ["targetPoints", _targetPoints],
            ["waypointPoints", _waypointPoints],
            ["roads", _roads],
            ["activeUnits", []],
            ["activeVehicles", []],
            ["pendingUnitSpawns", 0],
            ["pendingVehicleSpawns", 0]
        ];

        GVAR(spawners) set [_spawnerId, _spawner];

        if (_spawnOnlyInRange) then {
            if (isNil QGVAR(monitorPFH) || {GVAR(monitorPFH) < 0}) then {
                GVAR(monitorPFH) = [
                    {
                        call FUNC(monitorSpawnersServer);
                    },
                    3,
                    []
                ] call CBA_fnc_addPerFrameHandler;
            };
            call FUNC(monitorSpawnersServer);
        } else {
            for "_i" from 1 to _civilianCount do {
                [_spawnerId, "unit", 0] call FUNC(enqueueSpawnServer);
            };
            for "_i" from 1 to _vehicleCount do {
                [_spawnerId, "vehicle", 0] call FUNC(enqueueSpawnServer);
            };
        };
    },
    [
        _logic,
        _civilianCount,
        _vehicleCount,
        _waypointCount,
        _spawnOnlyInRange,
        _detectionArea,
        _minPlayerDist,
        _inAreaArray,
        _randomPosArea,
        _unitTemplates,
        _driverTemplates,
        _vehicleTemplates,
        _syncedPointLogics,
        _roads
    ],
    0.2
] call CBA_fnc_waitAndExecute;
