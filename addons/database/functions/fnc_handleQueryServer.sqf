#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Server network handler for query requests from clients.
 *
 * Arguments:
 * 0: Request ID <STRING>
 * 1: Sender client owner ID <NUMBER>
 * 2: Client unit object <OBJECT>
 * 3: Table name <STRING>
 * 4: Criteria <HASHMAP>
 * 5: Max results <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_requestId, _owner, _unit, _table, _crit, 50] call FUNC(handleQueryServer);
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requestId", "", [""]],
    ["_clientUnit", objNull, [objNull]],
    ["_tableName", "", [""]],
    ["_criteria", createHashMap, [createHashMap]],
    ["_maxResults", 50, [0]],
    ["_offset", 0, [0]]
];

if (!isServer || _requestId isEqualTo "") exitWith {};

if (
    !(_tableName in ["persons", "vehicles"])
    || {!([_senderOwner, _clientUnit] call FUNC(isAuthorizedServer))}
) exitWith {
    if (GVAR(debug)) then {
        [format ["handleQueryServer: Rejected query '%1' from client %2 (unit: %3)", _requestId, _senderOwner, _clientUnit]] call FUNC(log);
    };
    [_senderOwner, _requestId, false, [[], false]] call FUNC(replyServer);
};

private _startTime = diag_tickTime;
private _results = [_tableName, _criteria, _maxResults, _offset] call FUNC(queryServer);
if (GVAR(debug)) then {
    [format ["handleQueryServer: '%1' returned %2 records from '%3' in %4 ms", _requestId, count (_results select 0), _tableName, (diag_tickTime - _startTime) * 1000]] call FUNC(log);
};
[_senderOwner, _requestId, true, _results] call FUNC(replyServer);
