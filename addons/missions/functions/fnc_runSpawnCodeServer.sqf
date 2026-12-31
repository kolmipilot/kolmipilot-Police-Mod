#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Runs mission maker code of a custom mission after it was registered.
 *
 * Arguments:
 * 0: Mission ID <STRING>
 * 1: Mission <HASHMAP>
 * 2: Custom mission template <HASHMAP>
 * 3: Spawn point <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_missionId", "_mission", "_template", "_spawnPoint"];
if ((_mission get "source") isNotEqualTo "custom") exitWith {};

private _extra = (_mission get "data") get "extra";
{
    _x params ["_key", "_codeIndex"];
    {
        private _code = ((_template get _key) select _forEachIndex) select _codeIndex;
        if (!isNull _x && {_code isEqualType {}} && {_code isNotEqualTo {}}) then {
            [_x, _missionId] call _code;
        };
    } forEach (_extra get _key);
} forEach [["people", 10], ["vehicles", 8], ["props", 2]];

private _onSpawnCode = _template get "onSpawnCode";
if (_onSpawnCode isNotEqualTo {}) then {
    [
        _missionId,
        _spawnPoint getOrDefault ["pos", [0, 0, 0]],
        _spawnPoint getOrDefault ["dir", 0],
        _extra get "people",
        _extra get "vehicles",
        _extra get "props",
        _mission get "groups"
    ] call _onSpawnCode;
};
