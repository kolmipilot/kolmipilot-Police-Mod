#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Initializes server-side database storage and registers network event handlers.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call FUNC(initServer);
 *
 * Public: No
 */

if (!isServer) exitWith {};

// Initialize tables storage in missionNamespace
GVAR(tables) = createHashMap;

// Initialize core tables
["persons", "id"] call FUNC(createTableServer);
["vehicles", "vehicleId"] call FUNC(createTableServer);
["incidents", "id"] call FUNC(createTableServer);

// Register server-side CBA network events
[QGVAR(queryServer), {
    params ["_requestId", "_senderOwner", "_clientUnit", "_tableName", "_criteria", "_maxResults"];
    [_requestId, _senderOwner, _clientUnit, _tableName, _criteria, _maxResults] call FUNC(handleQueryServer);
}] call CBA_fnc_addEventHandler;

[QGVAR(getRecordServer), {
    params ["_requestId", "_senderOwner", "_clientUnit", "_tableName", "_recordId"];
    [_requestId, _senderOwner, _clientUnit, _tableName, _recordId] call FUNC(handleGetRecordServer);
}] call CBA_fnc_addEventHandler;

[QGVAR(saveRecordServer), {
    params ["_requestId", "_senderOwner", "_clientUnit", "_tableName", "_recordData"];
    [_requestId, _senderOwner, _clientUnit, _tableName, _recordData] call FUNC(handleSaveRecordServer);
}] call CBA_fnc_addEventHandler;

[QGVAR(deleteRecordServer), {
    params ["_requestId", "_senderOwner", "_clientUnit", "_tableName", "_recordId"];
    [_requestId, _senderOwner, _clientUnit, _tableName, _recordId] call FUNC(handleDeleteRecordServer);
}] call CBA_fnc_addEventHandler;

[QGVAR(syncPlayerServer), {
    params [["_player", objNull, [objNull]], ["_uid", "", [""]], ["_name", "", [""]]];
    if (isNull _player || _uid isEqualTo "") exitWith {};

    _player setVariable [QGVAR(cachedIdentityName), _name, true];
    _player setVariable [QGVAR(cachedIdentityUid), _uid, true];
    private _personId = _player getVariable [QGVAR(personId), ""];
    if (_personId isNotEqualTo "") then {
        private _person = ["persons", _personId] call FUNC(getRecordServer);
        if (count _person > 0) then {
            _person set ["isPlayer", true];
            _person set ["uid", _uid];
            _person set ["fullName", _name];
            private _parts = _name splitString " ";
            private _firstName = if (_parts isNotEqualTo []) then { _parts select 0 } else { _name };
            private _lastName = if (count _parts > 1) then { (_parts select [1, count _parts]) joinString " " } else { "" };
            _person set ["firstName", _firstName];
            _person set ["lastName", _lastName];
            _person set ["netId", netId _player];
            ["persons", _person] call FUNC(setRecordServer);
            [QGVAR(recordChanged), ["persons", _personId, "save"]] call CBA_fnc_globalEvent;
        };
    };
}] call CBA_fnc_addEventHandler;

private _pendingPersons = missionNamespace getVariable [QGVAR(pendingPersonRegistrations), []];
missionNamespace setVariable [QGVAR(pendingPersonRegistrations), []];
{
    _x call FUNC(registerConfiguredPerson);
} forEach _pendingPersons;

private _pendingVehicles = missionNamespace getVariable [QGVAR(pendingVehicleRegistrations), []];
missionNamespace setVariable [QGVAR(pendingVehicleRegistrations), []];
{
    _x call FUNC(registerVehicleServer);
} forEach _pendingVehicles;

if (GVAR(debug)) then {
    ["Database server backend initialized successfully."] call FUNC(log);
};
