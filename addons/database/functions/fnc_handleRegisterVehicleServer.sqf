#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns the record of an encountered vehicle, creating it with its driver as owner when registration is enabled.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Request ID <STRING>
 * 2: Client unit <OBJECT>
 * 3: Vehicle <OBJECT>
 * 4: Known plate <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requestId", "", [""]],
    ["_clientUnit", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]],
    ["_plate", "", [""]]
];
if (!isServer || _requestId isEqualTo "") exitWith {};

private _record = createHashMap;
if (
    [_senderOwner, _clientUnit] call FUNC(isAuthorizedServer)
    && {!isNull _vehicle}
    && {alive _vehicle}
    && {_vehicle isKindOf "AllVehicles"}
    && {!(_vehicle isKindOf "CAManBase")}
    && {_clientUnit distance _vehicle <= MAX_ENCOUNTER_DISTANCE}
) then {
    private _vehicleId = _vehicle getVariable [QGVAR(vehicleId), ""];
    _record = ["vehicles", _vehicleId] call FUNC(getRecordServer);

    // Encounter registration never replaces an existing vehicle record.
    if (count _record == 0 && GVAR(enableEncounterRegistration)) then {
        private _ownerId = if (isNull driver _vehicle || {(driver _vehicle) isKindOf "Animal"}) then {
            ""
        } else {
            ([driver _vehicle] call FUNC(registerEncounterServer)) getOrDefault ["id", ""]
        };
        private _result = [_vehicle, _plate, _ownerId] call FUNC(registerVehicleServer);
        if (_result select 0) then {
            _record = ["vehicles", _result select 1] call FUNC(getRecordServer);
        };
    };
};
[_senderOwner, _requestId, count _record > 0, [_record getOrDefault ["vehicleId", ""], _record]] call FUNC(replyServer);
