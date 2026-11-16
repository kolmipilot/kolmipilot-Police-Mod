#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Function handles escape of a unit in a loop until police is lost, unit surrenders, or decides to fight back.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Dangerous (Aggression multiplier 0-10) <NUMBER> (default: 0)
 * 2: Start attack immediately <BOOL> (default: false)
 * 3: Initial police target <OBJECT> (default: objNull)
 *
 * Return Value:
 * None
 *
 * Example:
 * [civ1, 5] call kolmip_interactions_fnc_startEscape;
 *
 * Public: No
 */
params [
    "_unit",
    ["_dangerous", 0],
    ["_startAttackImmediately", false, [true]],
    ["_initialTarget", objNull, [objNull]]
];

TRACE_2("startEscape called",_unit,_dangerous);

if (!alive _unit || {!local _unit} || {isPlayer _unit}) exitWith {
    TRACE_3("startEscape exit - unit dead, not local, or is player",_unit,alive _unit,local _unit);
};
if (_unit getVariable [QGVAR(escapeActive), false]) exitWith {};

_dangerous = (_dangerous max 0) min 10;
if (_dangerous <= 0) exitWith {
    [_unit] call FUNC(surrenderUnit);
};

_unit setVariable [QGVAR(escapeActive), true, true];
_unit setVariable [QGVAR(escapeDangerous), _dangerous];
_unit setVariable [QGVAR(escapeCount), 0];
_unit setVariable [QGVAR(escapeTarget), _initialTarget];

private _fnc_findNearestPolice = {
    params ["_unit", ["_searchRadius", 250]];

    private _nearUnits = ((allUnits - [_unit]) inAreaArray [getPosATL _unit, _searchRadius, _searchRadius, 0, false]) select {
        alive _x && {_x getVariable [QEGVAR(common,isPolice), false]}
    };

    TRACE_3("findNearestPolice scanning",_unit,count _nearUnits,QEGVAR(common,isPolice));

    if (_nearUnits isEqualTo []) exitWith {
        TRACE_1("findNearestPolice - no police found",_unit);
        objNull
    };

    private _sorted = _nearUnits apply {[_unit distanceSqr _x, _x]};
    _sorted sort true;
    private _police = (_sorted # 0) # 1;

    TRACE_3("findNearestPolice - found police",_unit,_police,objectParent _police);
    _police
};

private _fnc_clearEscapeState = {
    params ["_unit", ["_ejectFromVehicle", true], ["_clearBehaviorActive", true]];

    if (_ejectFromVehicle && {!isNull objectParent _unit}) then {
        moveOut _unit;
        unassignVehicle _unit;
    };

    private _group = group _unit;
    for "_i" from (count waypoints _group - 1) to 0 step -1 do {
        deleteWaypoint [_group, _i];
    };

    private _surrenderEventHandler = _unit getVariable [QGVAR(escapeSurrenderEventHandler), -1];
    if (_surrenderEventHandler >= 0) then {
        ["ace_captiveStatusChanged", _surrenderEventHandler] call CBA_fnc_removeEventHandler;
        _unit setVariable [QGVAR(escapeSurrenderEventHandler), nil];
    };

    _unit setVariable [QGVAR(escapeCount), nil];
    _unit setVariable [QGVAR(escapeDangerous), nil];
    _unit setVariable [QGVAR(escapeTarget), nil];
    _unit setVariable [QGVAR(escapeStepFnc), nil];
    _unit setVariable [QGVAR(escapeHelpers), nil];
    if (_clearBehaviorActive) then {
        _unit setVariable [QGVAR(escapeActive), false, true];
    };
};

private _fnc_triggerSurrender = {
    params ["_unit", "_fnc_clearEscapeState"];
    TRACE_1("triggerSurrender called",_unit);
    if (!alive _unit) exitWith {};

    [_unit, true, false] call _fnc_clearEscapeState;
    [_unit] call FUNC(surrenderUnit);
};

private _fnc_triggerAttack = {
    params ["_unit", "_target", ["_dangerous", 1], ["_escapeCount", 0], "_fnc_clearEscapeState"];
    TRACE_3("triggerAttack called",_unit,_dangerous,_escapeCount);
    if (!alive _unit || {isNull _target} || {!alive _target}) exitWith {};

    [_unit, true, false] call _fnc_clearEscapeState;

    private _group = createGroup east;
    [_unit] joinSilent _group;
    _group setBehaviour "COMBAT";
    _group setCombatMode "RED";
    _unit setCaptive false;
    _unit reveal [_target, 4];

    private _pistolChance = if (_dangerous >= 10) then {
        100
    } else {
        ((_dangerous - 2) * 10) + (_escapeCount * 12)
    };
    private _roll = random 100;
    TRACE_3("triggerAttack weapon roll",_unit,_pistolChance,_roll);

    private _hasMeleeMod = isClass (configFile >> "CfgPatches" >> "WBK_MeleeMechanics");

    if (_roll < _pistolChance || {!_hasMeleeMod}) then {
        TRACE_2("triggerAttack -> FUNC(attackPistol)",_unit,_hasMeleeMod);
        [_unit, _target] spawn FUNC(attackPistol);
    } else {
        TRACE_1("triggerAttack -> FUNC(attackMeleFists)",_unit);
        [_unit, _target] spawn FUNC(attackMeleFists);
    };
};

private _fnc_runWaypoint = {
    params ["_unit", ["_distance", 150], ["_searchRadius", 250]];

    TRACE_3("runWaypoint called",_unit,_distance,_searchRadius);

    if (!alive _unit || {!local _unit}) exitWith {
        TRACE_1("runWaypoint exit - dead or not local",_unit);
    };

    private _helpers = _unit getVariable [QGVAR(escapeHelpers), [{objNull}, {}, {}, {}]];
    private _fnc_findNearestPolice = _helpers # 0;
    private _fnc_triggerAttack = _helpers # 1;
    private _fnc_triggerSurrender = _helpers # 2;
    private _fnc_clearEscapeState = _helpers # 3;

    if (
        _unit getVariable [QGVAR(surrenderedForPolice), false]
        || {_unit getVariable [QEGVAR(captives,isSurrendering), false]}
    ) exitWith {
        TRACE_1("runWaypoint detected external surrender",_unit);
        [_unit, _fnc_clearEscapeState] call _fnc_triggerSurrender;
    };

    private _nearestPolice = [_unit, _searchRadius] call _fnc_findNearestPolice;
    if (isNull _nearestPolice) then {
        private _escapeTarget = _unit getVariable [QGVAR(escapeTarget), objNull];
        if (!isNull _escapeTarget && {alive _escapeTarget}) then {
            _nearestPolice = _escapeTarget;
        };
    };

    if (isNull _nearestPolice) exitWith {
        TRACE_1("runWaypoint - police lost, calming down",_unit);
        [_unit, false] call _fnc_clearEscapeState;
        _unit setBehaviour "SAFE";
        _unit setSpeedMode "LIMITED";
    };

    private _dangerous = _unit getVariable [QGVAR(escapeDangerous), 0];
    private _escapeCount = _unit getVariable [QGVAR(escapeCount), 0];
    private _distToPolice = _unit distance _nearestPolice;

    if (_dangerous >= 10 && {_escapeCount >= 10}) exitWith {
        TRACE_2("runWaypoint reached maximum danger escape limit",_unit,_escapeCount);
        [_unit, _nearestPolice, _dangerous, _escapeCount, _fnc_clearEscapeState] call _fnc_triggerAttack;
    };

    // Szansa na przerwanie ucieczki rośnie wraz ze zmęczeniem (_escapeCount) i bliskością policji
    private _corneredBonus = [0, 30] select (_distToPolice < 20);
    private _breakChance = if (_dangerous >= 10) then {
        0
    } else {
        (15 + (_escapeCount * 14) + _corneredBonus) - (_dangerous * 1.2)
    };
    private _breakRoll = random 100;

    TRACE_4("runWaypoint break check",_unit,_escapeCount,_breakChance,_breakRoll);

    if (_breakRoll < _breakChance) exitWith {
        private _surrenderChance = ((10 - _dangerous) * 10) + (_escapeCount * 2);
        private _decisionRoll = random 100;

        TRACE_4("runWaypoint surrender vs fight",_unit,_dangerous,_surrenderChance,_decisionRoll);

        if (_decisionRoll < _surrenderChance) then {
            [_unit, _fnc_clearEscapeState] call _fnc_triggerSurrender;
        } else {
            [_unit, _nearestPolice, _dangerous, _escapeCount, _fnc_clearEscapeState] call _fnc_triggerAttack;
        };
    };

    _unit setVariable [QGVAR(escapeCount), _escapeCount + 1];

    private _dirAway = _nearestPolice getDir _unit;
    private _escapePos = _unit getPos [_distance, _dirAway];

    if (surfaceIsWater _escapePos) then {
        private _safePos = [_escapePos, 0, 50, 1, 0, 0, 0] call BIS_fnc_findSafePos;
        if (_safePos isNotEqualTo []) then {
            _escapePos = _safePos;
        };
    };

    TRACE_3("runWaypoint creating waypoint",_unit,_dirAway,_escapePos);

    private _group = group _unit;
    for "_i" from (count waypoints _group - 1) to 0 step -1 do {
        deleteWaypoint [_group, _i];
    };

    _unit enableAI "PATH";
    _unit enableAI "MOVE";

    private _wp = _group addWaypoint [_escapePos, 0];
    _wp setWaypointType "MOVE";
    _wp setWaypointSpeed "FULL";
    _wp setWaypointBehaviour "AWARE";
    _wp setWaypointCombatMode "BLUE";
    _wp setWaypointCompletionRadius 8;

    _unit setVariable [QGVAR(escapeStepFnc), _fnc_runWaypoint];

    _wp setWaypointStatements [
        "true",
        format [
            "if (!isNil 'this' && {alive this}) then { private _fnc_runWaypoint = this getVariable ['%1', {}]; private _dist = [150, 300] select (!isNull objectParent this); [this, _dist, 250] call _fnc_runWaypoint; };",
            QGVAR(escapeStepFnc)
        ]
    ];

    _group setCurrentWaypoint _wp;
    TRACE_2("runWaypoint waypoint assigned",_unit,waypoints _group);
};

_unit setVariable [QGVAR(escapeHelpers), [_fnc_findNearestPolice, _fnc_triggerAttack, _fnc_triggerSurrender, _fnc_clearEscapeState]];

private _surrenderEventHandler = [
    "ace_captiveStatusChanged",
    {
        params ["_unit", "_state", ["_reason", ""]];
        if (
            !_state
            || {_reason isNotEqualTo "SetSurrendered"}
            || {isNull _unit}
            || {!local _unit}
            || {!(_unit getVariable [QGVAR(escapeActive), false])}
        ) exitWith {};

        private _helpers = _unit getVariable [QGVAR(escapeHelpers), []];
        if (count _helpers < 4) exitWith {};
        [_unit, _helpers # 3] call (_helpers # 2);
    }
] call CBA_fnc_addEventHandler;
_unit setVariable [QGVAR(escapeSurrenderEventHandler), _surrenderEventHandler];

if (_startAttackImmediately) exitWith {
    private _nearestPolice = if (!isNull _initialTarget && {alive _initialTarget}) then {
        _initialTarget
    } else {
        [_unit, 250] call _fnc_findNearestPolice
    };
    if (isNull _nearestPolice) then {
        [_unit, 150, 250] call _fnc_runWaypoint;
    } else {
        [_unit, _nearestPolice, _dangerous, 0, _fnc_clearEscapeState] call _fnc_triggerAttack;
    };
};

private _inVeh = !isNull objectParent _unit;
TRACE_2("startEscape vehicle check",_unit,_inVeh);

if (_inVeh) then {
    if (random 100 > 80) then {
        TRACE_1("startEscape ejecting from vehicle",_unit);
        moveOut _unit;
        unassignVehicle _unit;
        [
            {
                params ["_unit", "_fnc_runWaypoint"];
                [_unit, 150, 250] call _fnc_runWaypoint;
            },
            [_unit, _fnc_runWaypoint],
            0.5
        ] call CBA_fnc_waitAndExecute;
    } else {
        [_unit, 300, 250] call _fnc_runWaypoint;
    };
} else {
    [_unit, 150, 250] call _fnc_runWaypoint;
};
