#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Assigns the nearest free patrol to a mission incident, depending on the dispatch mode.
 *
 * Arguments:
 * 0: Incident ID <STRING>
 * 1: Incident <HASHMAP>
 *
 * Return Value:
 * Assigned officer or objNull <OBJECT>
 *
 * Public: No
 */

params ["_incidentId", "_incident"];

if ((_incident getOrDefault ["assignedUnits", []]) isNotEqualTo [] || {(_incident getOrDefault ["respondingUnits", []]) isNotEqualTo []}) exitWith { objNull };

private _mode = ["autoDispatchMode", DISPATCH_AUTO] call FUNC(getSettingServer);
if (_mode == DISPATCH_MANUAL) exitWith { objNull };

private _police = call FUNC(getOnlinePoliceServer);
if (_mode == DISPATCH_AUTO && {count _police > 1}) then {
    private _dispatchers = missionNamespace getVariable [QEGVAR(database,dispatcherUnits), []];
    if (_dispatchers findIf { alive _x && {isPlayer _x} } != -1) then {
        _mode = DISPATCH_MANUAL;
    };
};
if (_mode == DISPATCH_MANUAL) exitWith { objNull };

private _busyUnits = [];
if (["excludeBusyPatrols", true] call FUNC(getSettingServer)) then {
    private _busyIds = [];
    {
        if ((_y getOrDefault ["status", ""]) isNotEqualTo "Completed") then {
            _busyIds append (_y getOrDefault ["assignedUnits", []]);
            _busyIds append (_y getOrDefault ["respondingUnits", []]);
        };
    } forEach ((["incidents"] call EFUNC(database,getTableServer)) get "records");
    _busyUnits = _police select { (_x getVariable [QEGVAR(database,personId), ""]) in _busyIds };
};

private _officer = [_incident getOrDefault ["position", []], -1, true, _busyUnits] call EFUNC(common,findNearestPatrol);
if (["debug", false] call FUNC(getSettingServer)) then {
    [format ["Auto dispatch for '%1': nearest=%2, busy=%3", _incidentId, _officer, count _busyUnits]] call FUNC(log);
};
if (isNull _officer) exitWith { objNull };

[objNull, _officer] select ([_incidentId, [_officer]] call EFUNC(tablet,assignUnitsServer))
