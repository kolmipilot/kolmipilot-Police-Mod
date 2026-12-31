#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lists what the officer can say now. Hidden facts are checked here and never sent.
 *
 * Arguments:
 * 0: Session <HASHMAP>
 *
 * Return Value:
 * Choices [id, key] <ARRAY>
 *
 * Public: No
 */

params ["_session"];
private _asked = _session get "asked";
private _facts = _session get "knownFacts";
private _person = _session get "person";
private _choices = [];

if ((_session getOrDefault ["menu", ""]) isEqualTo "penalty") exitWith {
    [
        ["penalty_warning", LSTRING(Choice_Warning)],
        ["penalty_speeding", LSTRING(Choice_TicketSpeeding)],
        ["penalty_disorder", LSTRING(Choice_TicketDisorder)],
        ["penalty_parking", LSTRING(Choice_TicketParking)],
        ["penalty_documents", LSTRING(Choice_TicketDocuments)],
        ["penalty_back", LSTRING(Choice_Back)]
    ]
};

if ((_session getOrDefault ["menu", ""]) isEqualTo "check") exitWith {
    if (EGVAR(interactions,enableRadioCheck)) then {
        _choices pushBack ["radio_id", LSTRING(Choice_RadioId)];
        _choices pushBack ["radio_license", LSTRING(Choice_RadioLicense)];
    };
    _choices pushBack ["tablet", LSTRING(Choice_Tablet)];
    if !("wanted" in _asked) then { _choices pushBack ["wanted", LSTRING(Choice_Wanted)] };
    _choices pushBack ["check_back", LSTRING(Choice_Back)];
    _choices
};

if !("explain" in _asked) then { _choices pushBack ["explain", LSTRING(Choice_Explain)] };
if !("purpose" in _asked) then { _choices pushBack ["purpose", LSTRING(Choice_Purpose)] };
if !("witness" in _asked || {(_person getVariable [QEGVAR(interactions,scenario), ""]) isNotEqualTo ""}) then {
    _choices pushBack ["witness", LSTRING(Choice_Witness)];
};
{
    private _id = format ["scenario_%1", _forEachIndex];
    if !(_id in _asked) then { _choices pushBack [_id, _x select 0] };
} forEach (GVAR(scenarios) getOrDefault [_person getVariable [QEGVAR(interactions,scenario), ""], []]);

if !("identity" in _facts) then {
    _choices pushBack ([["id", LSTRING(Choice_Id)], ["insist_id", LSTRING(Choice_InsistId)]] select ("id" in _asked));
};
if ("identity" in _facts) then { _choices pushBack ["check", LSTRING(Choice_Check)] };
if !("searched" in _facts) then {
    _choices pushBack ([["search", LSTRING(Choice_Search)], ["insist_search", LSTRING(Choice_InsistSearch)]] select ("search" in _asked));
};
if ("emptySearch" in _facts && {!("apologise" in _asked)}) then { _choices pushBack ["apologise", LSTRING(Choice_Apologise)] };
if ("identity" in _facts && {!("penalty" in _facts)}) then { _choices pushBack ["penalty", LSTRING(Choice_Penalty)] };
if (((_session get "profile") get "stress") >= 30) then { _choices pushBack ["calm", LSTRING(Choice_Calm)] };
if !(_person getVariable ["ace_captives_isHandcuffed", false]) then {
    if !(_person getVariable [QEGVAR(interactions,surrenderedForPolice), false]) then { _choices pushBack ["arrest", LSTRING(Choice_Arrest)] };
    _choices pushBack ["release", LSTRING(Choice_Release)];
};
_choices pushBack ["end", LSTRING(Choice_End)];
_choices
