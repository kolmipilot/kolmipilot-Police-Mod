#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Starts or resumes a conversation. The person can run away before saying anything.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Officer <OBJECT>
 * 2: Person <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_person", objNull, [objNull]]
];
if (
    !([_senderOwner, _officer] call EFUNC(common,isValidSender))
    || {!alive _officer}
    || {!([_officer, _person] call FUNC(canTalk))}
) exitWith {};

private _session = _person getVariable [QGVAR(session), createHashMap];
if (_session getOrDefault ["active", false] && {(_session get "officer") isNotEqualTo _officer}) exitWith {
    [QGVAR(closed), [-1, LSTRING(Msg_Busy)], _officer] call CBA_fnc_targetEvent;
};
// An officer talks to one person at a time.
{
    private _other = GVAR(sessions) get _x;
    if ((_other get "officer") isEqualTo _officer) then { [_other] call FUNC(endSessionServer) };
} forEach keys GVAR(sessions);

private _isNew = count _session == 0;
if (_isNew) then {
    GVAR(sessionCounter) = GVAR(sessionCounter) + 1;
    _session = createHashMapFromArray [
        ["id", GVAR(sessionCounter)],
        ["person", _person],
        ["profile", [_person] call EFUNC(interactions,getCivilianProfileServer)],
        ["state", "created"],
        ["asked", createHashMap],
        ["knownFacts", createHashMap],
        ["history", []]
    ];
    _person setVariable [QGVAR(session), _session];
};
_session set ["officer", _officer];
_session set ["active", true];
GVAR(sessions) set [_session get "id", _session];

private _stopTarget = [objectParent _person, _person] select (isNull objectParent _person);
if (_isNew && {!(_person getVariable [QEGVAR(interactions,surrenderedForPolice), false])}) then {
    [_session, "pre_dialogue_check"] call FUNC(setStateServer);
    private _isStopped = _stopTarget getVariable [QEGVAR(interactions,stoppedForPolice), false];
    private _reaction = if (_isStopped) then { "stop" } else { [_person] call EFUNC(interactions,decideStopServer) };
    if (_reaction isNotEqualTo "stop") exitWith {
        [_session, _reaction, LSTRING(Msg_RanAway)] call FUNC(escalateServer);
    };
};
if !(_session get "active") exitWith {};

if (
    !(_person getVariable [QEGVAR(interactions,surrenderedForPolice), false])
    && {!(_person getVariable ["ace_captives_isHandcuffed", false])}
    && {!(_stopTarget getVariable [QEGVAR(interactions,stoppedForPolice), false])}
) then {
    ["stop", _stopTarget, _officer] call EFUNC(interactions,performActionServer);
};
[QGVAR(faceOfficer), [_person, _officer], _person] call CBA_fnc_targetEvent;

if (GVAR(monitorHandle) == -1) then {
    GVAR(monitorHandle) = [LINKFUNC(monitorSessionsServer), 2, []] call CBA_fnc_addPerFrameHandler;
};

[_session, "initial_contact"] call FUNC(setStateServer);
if (_isNew) then {
    _session set ["menu", ""];
} else {
    // The officer comes back to the place where the conversation stopped.
    if ((_session get "menu") isEqualTo "check") then { _session set ["menu", ""] };
    private _resumeState = _session getOrDefault ["resumeState", ""];
    if (_resumeState in ["identity_provided", "wanted_revealed", "cooperative", "uncooperative"]) then {
        [_session, _resumeState] call FUNC(setStateServer);
    };
};
private _isAimed = _isNew && {[_officer] call FUNC(isWeaponAimed)};
if (_isAimed) then {
    [_session, 20] call FUNC(changeStressServer);
    [TRUST_PRESSURE] call FUNC(changeTrustServer);
};
private _greeting = if (_isNew) then {
    private _mood = switch (true) do {
        case (((_session get "profile") get "stress") >= 50): { "greeting_nervous" };
        case (((_session get "profile") get "compliance") < 35 || {GVAR(enableTrust) && {GVAR(trust) < 25}}): { "greeting_rude" };
        default { "greeting_calm" };
    };
    [[SPEAKER_OFFICER, LSTRING(Officer_Greeting)], [SPEAKER_PERSON, [_mood] call FUNC(selectLineServer)]]
} else {
    []
};
if (_isAimed) then { _greeting pushBack [SPEAKER_SYSTEM, LSTRING(System_WeaponFear)] };
[_session, _greeting, true] call FUNC(sendUpdateServer);
