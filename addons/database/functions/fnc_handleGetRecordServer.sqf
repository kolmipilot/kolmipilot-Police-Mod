#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Server network handler for get record requests from clients.
 *
 * Arguments:
 * 0: Request ID <STRING>
 * 1: Sender client owner ID <NUMBER>
 * 2: Client unit object <OBJECT>
 * 3: Table name <STRING>
 * 4: Record ID <STRING|NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_requestId, _owner, _unit, _table, _id] call FUNC(handleGetRecordServer);
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requestId", "", [""]],
    ["_clientUnit", objNull, [objNull]],
    ["_tableName", "", [""]],
    ["_recordId", "", [""]],
    ["_lookupField", "", [""]]
];

if (!isServer || _requestId isEqualTo "") exitWith {};

if (
    !(_tableName in ["persons", "vehicles"])
    || {!([_senderOwner, _clientUnit] call FUNC(isAuthorizedServer))}
) exitWith {
    if (GVAR(debug)) then {
        [format ["handleGetRecordServer: Rejected get request '%1' from client %2 (unit: %3)", _requestId, _senderOwner, _clientUnit]] call FUNC(log);
    };
    [_senderOwner, _requestId, false, createHashMap] call FUNC(replyServer);
};

if (_lookupField isNotEqualTo "") then {
    _recordId = [_tableName, _lookupField, _recordId] call FUNC(findRecordIdServer);
};
private _record = [_tableName, _recordId] call FUNC(getRecordServer);
[_senderOwner, _requestId, count _record > 0, _record] call FUNC(replyServer);
