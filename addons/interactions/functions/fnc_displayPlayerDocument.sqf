#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Displays a player document to a nearby recipient using ACE structured text.
 *
 * Arguments:
 * 0: Player showing the document <OBJECT>
 * 1: Document type <STRING>
 * 2: Player name <STRING>
 * 3: Person record ID <STRING>
 * 4: Display directly to the player showing the document <BOOL> (Default: false)
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_unit", objNull, [objNull]],
    ["_documentType", "", [""]],
    ["_name", "", [""]],
    ["_recordId", "", [""]],
    ["_showToPresenter", false, [false]]
];
if (
    !hasInterface
    || {isNull _unit}
    || {!([_unit] call ace_common_fnc_isPlayer)}
    || {isNull ACE_player}
    || {!_showToPresenter && {ACE_player distance _unit > 5}}
    || {!_showToPresenter && {_unit isEqualTo ACE_player}}
) exitWith {};

private _heading = switch (_documentType) do {
    case "id": { LLSTRING(Document_Identity) };
    case "drivingLicense": { LLSTRING(Document_DrivingLicense) };
    case "weaponLicense": { LLSTRING(Document_WeaponLicense) };
    case "emsLicense": { LLSTRING(Document_EmsLicense) };
    case "policeBadge": { LLSTRING(Document_PoliceBadge) };
    default { "" };
};
if (_heading isEqualTo "") exitWith {};

private _text = format [
    "<t size='1.1' color='#7fc8ff'>%1</t><br/>%2: %3",
    _heading,
    LLSTRING(Document_Name),
    _name
];
if (_recordId isNotEqualTo "") then {
    _text = _text + format ["<br/>%1: %2", LLSTRING(Document_Record), _recordId];
};
if (_documentType in ["drivingLicense", "weaponLicense", "emsLicense"]) then {
    _text = _text + format ["<br/><t color='#80d080'>%1</t>", LLSTRING(Document_Valid)];
};

[_text, 5, ACE_player, 12] call ace_common_fnc_displayTextStructured;
