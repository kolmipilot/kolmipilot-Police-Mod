#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Shows new lines and the currently available choices.
 *
 * Arguments:
 * 0: Session ID <NUMBER>
 * 1: Person <OBJECT>
 * 2: Known name, empty when unknown <STRING>
 * 3: Status key <STRING>
 * 4: Lines [speaker, key, arguments] <ARRAY>
 * 5: Choices [id, key] <ARRAY>
 * 6: Replace the history <BOOL>
 * 7: Public trust in percent, -1 when disabled <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_sessionId", "_person", "_name", "_status", "_lines", "_choices", ["_isFull", false], ["_trust", -1]];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) then {
    // An answer that arrives after the window was closed must not open it again.
    if (!_isFull) exitWith {};
    createDialog QGVAR(dialog);
    _display = uiNamespace getVariable [QGVAR(display), displayNull];
};
if (isNull _display) exitWith {};
GVAR(sessionId) = _sessionId;
GVAR(person) = _person;
// The radio needs the data from the ID.
if (_name isNotEqualTo "") then {
    private _requests = (player getVariable [QEGVAR(interactions,requestedDocuments), []]) select { !isNull (_x select 0) };
    { _requests pushBackUnique [_person, _x] } forEach ["id", "license"];
    player setVariable [QEGVAR(interactions,requestedDocuments), _requests];
};
if (_isFull) then { GVAR(history) = [] };

{
    _x params ["_speaker", "_key", ["_arguments", []]];
    private _text = [_key, _arguments] call FUNC(formatLine);
    // Tags typed by players in a record must not change the layout.
    _text = (_text splitString "<>&") joinString "";
    private _prefix = switch (_speaker) do {
        case SPEAKER_OFFICER: { format ["<t color='#7fc8ff'>%1:</t> ", LLSTRING(Speaker_You)] };
        case SPEAKER_PERSON: { format ["<t color='#ffd27f'>%1:</t> ", LLSTRING(Speaker_Person)] };
        default { "<t color='#a0a0a0'>" };
    };
    GVAR(history) pushBack format ["%1%2%3", _prefix, _text, ["", "</t>"] select (_speaker == SPEAKER_SYSTEM)];
} forEach _lines;

(_display displayCtrl IDC_DIALOGUE_NAME) ctrlSetText ([_name, LLSTRING(Speaker_Unknown)] select (_name isEqualTo ""));
(_display displayCtrl IDC_DIALOGUE_STATUS) ctrlSetText (
    if (_trust < 0) then { localize _status } else { format ["%1 | %2: %3%4", localize _status, LLSTRING(Trust), _trust, "%"] }
);

private _group = _display displayCtrl IDC_DIALOGUE_HISTORY_GROUP;
private _text = _group controlsGroupCtrl IDC_DIALOGUE_HISTORY;
_text ctrlSetStructuredText parseText (GVAR(history) joinString "<br/>");
private _position = ctrlPosition _text;
_position set [3, (ctrlTextHeight _text) max (0.320 * safeZoneH)];
_text ctrlSetPosition _position;
_text ctrlCommit 0;
// The scroll range is updated in the next frame.
[{ (_this select 0) ctrlSetScrollValues [1, -1] }, [_group]] call CBA_fnc_execNextFrame;

uiNamespace setVariable [QGVAR(choices), _choices];
for "_i" from 0 to (MAX_CHOICES - 1) do {
    private _button = _display displayCtrl (IDC_DIALOGUE_CHOICE + _i);
    private _choice = _choices param [_i, []];
    _button ctrlShow (_choice isNotEqualTo []);
    _button ctrlEnable (_choice isNotEqualTo []);
    if (_choice isNotEqualTo []) then {
        _button ctrlSetText format ["%1. %2", _i + 1, localize (_choice select 1)];
    };
};
