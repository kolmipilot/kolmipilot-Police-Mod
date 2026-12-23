#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Retrieves or registers a person record after an officer initiates an interaction.
 *
 * Arguments:
 * 0: Person <OBJECT>
 * 1: Interaction type ("id"|"license"|"purpose") <STRING>
 * 2: Show interaction result <BOOL> (Default: true)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_target", objNull, [objNull]],
    ["_interaction", "", [""]],
    ["_showResult", true, [true]]
];
if (isNull _target || {!(_target isKindOf "CAManBase")} || {_target isKindOf "Animal"} || {_target isEqualTo player}) exitWith {};
private _incapacitated = !alive _target
    || {lifeState _target isEqualTo "INCAPACITATED"}
    || {_target getVariable ["ace_isUnconscious", false]};
if (_interaction isNotEqualTo "id" && {isPlayer _target || {_incapacitated}}) exitWith {};
if (_interaction isEqualTo "id" && {isPlayer _target && {!_incapacitated}}) exitWith {};
if !([player] call FUNC(canUsePoliceActions)) exitWith {};

private _requestPurpose = {
    params ["_target", "_showResult"];
    if (_showResult) then {
        [QGVAR(encounterRequest), [clientOwner, player, _target, "purpose"]] call CBA_fnc_serverEvent;
    };
};
private _showMissing = {
    params ["_showResult"];
    if (_showResult) then {
        [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_NoPersonRecord)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
    };
};
private _showRecord = {
    params ["_record", "_args"];
    _args params ["_target", "_interaction", "_showResult", "_requestPurpose"];
    if (_interaction isEqualTo "purpose") exitWith {
        [_target, _showResult] call _requestPurpose;
    };
    if (_showResult) then {
        [_target, _interaction, _record] call FUNC(showEncounterPerson);
    };
};
private _registerPerson = {
    params ["_target", "_interaction", "_showResult", "_missingCallback", "_requestPurpose"];
    if (!EGVAR(database,enableEncounterRegistration)) exitWith {
        if (_interaction isEqualTo "purpose") then {
            [_target, _showResult] call _requestPurpose;
        } else {
            private _cachedName = _target getVariable [QEGVAR(database,cachedIdentityName), ""];
            if (_interaction isEqualTo "id" && {_showResult} && {_cachedName isNotEqualTo ""}) then {
                [_target, "id", createHashMapFromArray [["fullName", _cachedName]]] call FUNC(showEncounterPerson);
            } else {
                [_showResult] call _missingCallback;
            };
        };
    };

    [
        _target,
        createHashMap,
        {
            params ["_result", "_args", "_success"];
            _args params ["_target", "_interaction", "_showResult", "_missingCallback", "_requestPurpose"];
            if (!_success || {count _result < 2}) exitWith {
                [_showResult] call _missingCallback;
            };
            if (_interaction isEqualTo "purpose") exitWith {
                [_target, _showResult] call _requestPurpose;
            };
            if (_showResult) then {
                [_target, _interaction, _result select 1] call FUNC(showEncounterPerson);
            };
        },
        [_target, _interaction, _showResult, _missingCallback, _requestPurpose]
    ] call EFUNC(database,registerUnit);
};

[
    _target,
    {
        params ["_record", "_args", "_found"];
        _args params ["_target", "_interaction", "_showResult", "_registerPerson", "_showRecord", "_showMissing", "_requestPurpose"];
        if (_found) exitWith {
            [_record, [_target, _interaction, _showResult, _requestPurpose]] call _showRecord;
        };
        [_target, _interaction, _showResult, _showMissing, _requestPurpose] call _registerPerson;
    },
    [_target, _interaction, _showResult, _registerPerson, _showRecord, _showMissing, _requestPurpose]
] call EFUNC(database,getPersonByUnit);
