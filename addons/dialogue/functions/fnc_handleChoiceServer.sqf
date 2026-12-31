#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Runs an officer's choice and decides the person's answer.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Officer <OBJECT>
 * 2: Session ID <NUMBER>
 * 3: Choice ID <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_officer", objNull, [objNull]],
    ["_sessionId", -1, [0]],
    ["_choice", "", [""]]
];
if (!([_senderOwner, _officer] call EFUNC(common,isValidSender)) || {!alive _officer}) exitWith {};
private _session = GVAR(sessions) getOrDefault [_sessionId, createHashMap];
if ((_session getOrDefault ["officer", objNull]) isNotEqualTo _officer) exitWith {};
private _person = _session get "person";
if (!alive _person || {_person distance _officer > SESSION_DISTANCE}) exitWith {
    [_session, LSTRING(Msg_Interrupted)] call FUNC(endSessionServer);
};

// Only choices that were offered are accepted.
private _available = [_session] call FUNC(getChoicesServer);
private _index = _available findIf { (_x select 0) isEqualTo _choice };
if (_index == -1) exitWith { [_session, []] call FUNC(sendUpdateServer) };

private _profile = _session get "profile";
private _facts = _session get "knownFacts";
private _asked = _session get "asked";
_asked set [_choice, true];
private _lines = [[SPEAKER_OFFICER, (_available select _index) select 1]];
private _fnc_reply = {
    params ["_group", ["_arguments", []]];
    _lines pushBack [SPEAKER_PERSON, [_group] call FUNC(selectLineServer), _arguments];
};

switch (_choice) do {
    case "explain": {
        [_session, -10] call FUNC(changeStressServer);
        [["explain_rude", "explain_ok"] select ([_session, 20] call FUNC(rollComplianceServer))] call _fnc_reply;
    };
    case "witness": {
        if (random 100 < ([50, GVAR(trust)] select GVAR(enableTrust)) + 20) then {
            private _hint = [_person] call FUNC(getWitnessHintServer);
            if (_hint isEqualTo []) then { ["witness_nothing"] call _fnc_reply } else { ["witness_saw", _hint] call _fnc_reply };
        } else {
            ["witness_refuse"] call _fnc_reply;
        };
    };
    case "apologise": {
        [_session, -15] call FUNC(changeStressServer);
        [TRUST_APOLOGY] call FUNC(changeTrustServer);
        ["apology"] call _fnc_reply;
    };
    case "penalty": {
        _asked deleteAt "penalty";
        _session set ["menu", "penalty"];
        _lines = [];
    };
    case "penalty_back": {
        _session set ["menu", ""];
        _lines = [];
    };
    case "penalty_warning": {
        _session set ["menu", ""];
        _facts set ["penalty", true];
        [_session, -10] call FUNC(changeStressServer);
        ["warning"] call _fnc_reply;
    };
    case "penalty_speeding";
    case "penalty_disorder";
    case "penalty_parking";
    case "penalty_documents": {
        _session set ["menu", ""];
        _facts set ["penalty", true];
        private _titleKey = createHashMapFromArray [
            ["penalty_speeding", LSTRING(Ticket_Speeding)],
            ["penalty_disorder", LSTRING(Ticket_Disorder)],
            ["penalty_parking", LSTRING(Ticket_Parking)],
            ["penalty_documents", LSTRING(Ticket_Documents)]
        ] get _choice;
        private _personId = ([_person] call EFUNC(database,registerEncounterServer)) getOrDefault ["id", ""];
        private _isSaved = ([_personId, _titleKey, "", 1, name _officer] call EFUNC(database,addCrimeServer)) select 0;
        [_session, 10] call FUNC(changeStressServer);
        ["ticket"] call _fnc_reply;
        _lines pushBack [SPEAKER_SYSTEM, [LSTRING(System_TicketNotSaved), LSTRING(System_TicketSaved)] select _isSaved, [_titleKey]];
    };
    case "purpose": {
        [format ["purpose_%1", _profile getOrDefault ["purpose", "unclear"]]] call _fnc_reply;
    };
    case "id";
    case "insist_id": {
        [_session, "awaiting_identity"] call FUNC(setStateServer);
        private _insisted = _choice isEqualTo "insist_id";
        if (_insisted) then {
            [_session, 10] call FUNC(changeStressServer);
            [TRUST_PRESSURE] call FUNC(changeTrustServer);
        };
        if ([_session, [25, 55] select _insisted] call FUNC(rollComplianceServer)) then {
            private _record = [_person] call EFUNC(database,registerEncounterServer);
            private _name = _record getOrDefault ["fullName", name _person];
            _facts set ["identity", true];
            _facts set ["name", _name];
            [_session, "identity_provided"] call FUNC(setStateServer);
            ["id_give"] call _fnc_reply;
            _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_Identity), [_name]];
        } else {
            [_session, "uncooperative"] call FUNC(setStateServer);
            ["id_refuse"] call _fnc_reply;
            if (_insisted) then { [_session] call FUNC(tryEscapeServer) };
        };
    };
    case "check": {
        [_session, "database_check"] call FUNC(setStateServer);
        private _record = [_person] call EFUNC(database,registerEncounterServer);
        _facts set ["checked", true];
        if ((_record getOrDefault ["id", ""]) isEqualTo "") exitWith {
            _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_NoRecord)];
            [_session, "cooperative"] call FUNC(setStateServer);
        };
        if (!(_record getOrDefault ["drivingLicense", true])) then {
            _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_NoLicense)];
        };
        private _crimes = count (_record getOrDefault ["criminalRecord", []]);
        if (_crimes > 0) then { _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_Crimes), [_crimes]] };

        if (_record getOrDefault ["isWanted", false]) then {
            _facts set ["wanted", true];
            [_session, "wanted_revealed"] call FUNC(setStateServer);
            private _reason = _record getOrDefault ["wantedReason", ""];
            _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_Wanted), [[_reason, LSTRING(System_NoReason)] select (_reason isEqualTo "")]];
            [["wanted_unaware", "wanted_aware"] select (_profile get "knowsWantedStatus")] call _fnc_reply;
            [_session, 30] call FUNC(changeStressServer);
            [_session] call FUNC(tryEscapeServer);
        } else {
            // A clean result says nothing about crimes that are not in the database.
            [_session, "cooperative"] call FUNC(setStateServer);
            _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_Clean)];
        };
    };
    case "search";
    case "insist_search": {
        private _insisted = _choice isEqualTo "insist_search";
        private _bonus = [-10, 30] select _insisted;
        if ((_profile get "category") isEqualTo "unregistered") then { _bonus = _bonus - 20 };
        if ("wanted" in _facts || {_person getVariable [QEGVAR(interactions,surrenderedForPolice), false]}) then { _bonus = 200 };
        if ([_session, _bonus] call FUNC(rollComplianceServer)) then {
            _facts set ["searched", true];
            ["search_agree"] call _fnc_reply;
            ([_person] call FUNC(getSearchResultServer)) params ["_items", "_suspicious"];
            if (_items isEqualTo []) then {
                _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_SearchEmpty)];
                if !("wanted" in _facts) then {
                    _facts set ["emptySearch", true];
                    [TRUST_EMPTY_SEARCH] call FUNC(changeTrustServer);
                };
            } else {
                _lines pushBack [SPEAKER_SYSTEM, LSTRING(System_SearchFound), [_items]];
            };
            if (_suspicious) then {
                _facts set ["suspicious", true];
                ["search_excuse"] call _fnc_reply;
                [_session, 25] call FUNC(changeStressServer);
                [_session] call FUNC(tryEscapeServer);
            };
        } else {
            [_session, "uncooperative"] call FUNC(setStateServer);
            [_session, 10] call FUNC(changeStressServer);
            ["search_refuse"] call _fnc_reply;
            if (_insisted) then { [_session] call FUNC(tryEscapeServer) };
        };
    };
    case "calm": {
        if (([_session, -25] call FUNC(changeStressServer)) < 30) then {
            _person setVariable [QEGVAR(interactions,calmed), true];
            [_session, "cooperative"] call FUNC(setStateServer);
            if !("calmed" in _facts) then {
                _facts set ["calmed", true];
                [TRUST_CALMED] call FUNC(changeTrustServer);
            };
            ["calm_ok"] call _fnc_reply;
        } else {
            ["calm_partly"] call _fnc_reply;
        };
    };
    case "arrest": {
        // People notice when somebody is arrested without a reason.
        if ((_profile get "category") isEqualTo "clean" && {!("suspicious" in _facts)}) then {
            [TRUST_WRONG_ARREST] call FUNC(changeTrustServer);
        };
        private _cooperates = (_profile get "stress") < 30 && {(_profile get "compliance") >= 60};
        private _action = if (_cooperates) then { "surrender" } else { [_person] call EFUNC(interactions,decideArrestServer) };
        if (_action isEqualTo "surrender") then {
            [_session, "compliant"] call FUNC(setStateServer);
            ["surrender", _person, _officer] call EFUNC(interactions,performActionServer);
            [_session, LSTRING(Msg_Surrendered)] call FUNC(endSessionServer);
        } else {
            [_session, _action, [LSTRING(Msg_RanAway), LSTRING(Msg_Attacks)] select (_action isEqualTo "attack")] call FUNC(escalateServer);
        };
    };
    case "release": {
        if ("explain" in _asked && {!("released" in _facts)} && {!("suspicious" in _facts)} && {!("wanted" in _facts)}) then {
            _facts set ["released", true];
            [TRUST_KIND_RELEASE] call FUNC(changeTrustServer);
        };
        private _stopTarget = [objectParent _person, _person] select (isNull objectParent _person);
        ["release", _stopTarget, _officer] call EFUNC(interactions,performActionServer);
        [_session, LSTRING(Msg_Released)] call FUNC(endSessionServer);
    };
    case "end": {
        [_session] call FUNC(endSessionServer);
    };
    default {
        // Scenario questions
        private _questions = GVAR(scenarios) getOrDefault [_person getVariable [QEGVAR(interactions,scenario), ""], []];
        private _question = _questions param [parseNumber (_choice select [9]), ["", []]];
        _lines pushBack [SPEAKER_PERSON, selectRandom (_question select 1)];
        [_session, 5] call FUNC(changeStressServer);
    };
};

if (_session get "active") then {
    [_session, _lines] call FUNC(sendUpdateServer);
};
