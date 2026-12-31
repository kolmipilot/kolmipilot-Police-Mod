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
if (_interaction isNotEqualTo "id" && {isPlayer _target || _incapacitated}) exitWith {};
if (_interaction isEqualTo "id" && {isPlayer _target && {!_incapacitated}}) exitWith {};
if !([player] call FUNC(canUsePoliceActions)) exitWith {};

[
    _target,
    {
        params ["_result", "_args", "_success"];
        _args params ["_target", "_interaction", "_showResult"];
        if (!_showResult) exitWith {};
        if (_interaction isEqualTo "purpose") exitWith {
            [QGVAR(encounterRequest), [player, _target, "purpose"]] call EFUNC(common,sendServerRequest);
        };

        // Without a stored record the server still returns the name printed on the ID card.
        private _record = _result select 1;
        if (_success || {_interaction isEqualTo "id" && {(_record getOrDefault ["fullName", ""]) isNotEqualTo ""}}) then {
            [_target, _interaction, _record] call FUNC(showEncounterPerson);
        } else {
            [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_NoPersonRecord)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
        };
    },
    [_target, _interaction, _showResult]
] call EFUNC(database,registerUnit);
