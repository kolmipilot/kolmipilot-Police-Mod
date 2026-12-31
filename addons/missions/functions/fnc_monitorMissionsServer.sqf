#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Watches active missions: police arrival, scenario ticks, completion, timeout and cleanup.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

if (!isServer) exitWith {};

private _players = call FUNC(getHumanPlayersServer);
private _police = call FUNC(getOnlinePoliceServer);
private _now = CBA_missionTime;
private _arrivalDistance = ["arrivalDistance", 50] call FUNC(getSettingServer);

{
    private _missionId = _x;
    private _mission = GVAR(activeMissions) get _missionId;
    private _objects = _mission get "objects";
    private _people = _objects select { !isNull _x && {_x isKindOf "CAManBase"} };

    // Record IDs are collected while the objects exist, because cleanup also covers deleted objects.
    private _recordIds = _mission get "recordIds";
    {
        private _personId = _x getVariable [QEGVAR(database,personId), ""];
        private _vehicleId = _x getVariable [QEGVAR(database,vehicleId), ""];
        if (_personId isNotEqualTo "") then { _recordIds pushBackUnique ["persons", _personId] };
        if (_vehicleId isNotEqualTo "") then { _recordIds pushBackUnique ["vehicles", _vehicleId] };
    } forEach (_objects select { !isNull _x });

    if ((_mission get "state") isEqualTo "active") then {
        private _center = if (_people isEqualTo []) then { (_mission get "data") get "pos" } else { getPosATL (_people select 0) };
        _mission set ["center", _center];

        if (!(_mission get "arrived") && {_police findIf { _x distance _center < _arrivalDistance } != -1}) then {
            _mission set ["arrived", true];
            [_missionId, _mission] call (_mission get "onArrivalFn");
            [QGVAR(missionArrived), [_missionId, _mission]] call CBA_fnc_localEvent;
        };
        [_missionId, _mission] call (_mission get "tickFn");

        private _incidentId = _mission get "incidentId";
        private _incident = if (_incidentId isEqualTo "") then { createHashMap } else { ["incidents", _incidentId] call EFUNC(database,getRecordServer) };
        private _status = _incident getOrDefault ["status", ""];
        private _responders = _incident getOrDefault ["respondingUnits", []];
        private _claimed = _police findIf {
            (_x getVariable [QEGVAR(database,personId), ""]) in _responders || {_x distance _center < 300}
        } != -1;

        if (_status isEqualTo "Open" && {_now >= (_mission get "nextDispatchTry")}) then {
            _mission set ["nextDispatchTry", _now + DISPATCH_RETRY_INTERVAL];
            [_incidentId, _incident] call FUNC(autoDispatchServer);
        };

        private _timeout = ["unclaimedTimeout", 1800] call FUNC(getSettingServer);
        private _expired = !_claimed && {_timeout > 0} && {_now - (_mission get "createdAt") > _timeout};
        // Suspects sent to prison are deleted, which ends the mission too.
        private _peopleGone = _mission get "hasPeople" && {_people isEqualTo []};
        if (_status isEqualTo "Completed" || _expired || _peopleGone) then {
            [_missionId, ["resolved", "expired"] select _expired] call FUNC(resolveMissionServer);
        };
    } else {
        private _delay = ["cleanupDelay", 120] call FUNC(getSettingServer);
        if (_now - (_mission get "completedAt") >= _delay) then {
            private _places = (_objects select { !isNull _x }) + [_mission get "center"];
            private _playerNear = _players findIf {
                private _player = _x;
                _places findIf { _player distance _x < CLEANUP_PLAYER_DISTANCE } != -1
            } != -1;
            if (!_playerNear) then {
                [_missionId] call FUNC(cleanupMissionServer);
            };
        };
    };
} forEach keys GVAR(activeMissions);
