#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Presents identity, license, or purpose information for the interacted person.
 *
 * Arguments:
 * 0: Person <OBJECT>
 * 1: Interaction type <STRING>
 * 2: Person record <HASHMAP>
 * 3: Purpose response key ("unclear"|"home"|"work") <STRING> (Default: "unclear")
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_target", objNull, [objNull]],
    ["_interaction", "", [""]],
    ["_record", createHashMap, [createHashMap]],
    ["_purpose", "unclear", [""]]
];
if (isNull _target) exitWith {
    [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_PersonLoadFailed)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
};

if (_interaction isEqualTo "purpose") exitWith {
    private _purposeText = switch (_purpose) do {
        case "home": { LLSTRING(Person_PurposeHome) };
        case "work": { LLSTRING(Person_PurposeWork) };
        default { LLSTRING(Person_PurposeResponse) };
    };
    [_purposeText, 3.3, player, 12] call ace_common_fnc_displayTextStructured;
};

if (count _record == 0) exitWith {
    [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_PersonLoadFailed)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
};

private _firstName = _record getOrDefault ["firstName", ""];
private _lastName = _record getOrDefault ["lastName", ""];
private _name = ([_firstName, _lastName] select {_x isNotEqualTo ""}) joinString " ";
if (_name isEqualTo "") then {
    _name = _record getOrDefault ["fullName", ""];
};
if (_name isEqualTo "") then {
    _name = _target getVariable [QEGVAR(database,cachedIdentityName), ""];
};
if (_name isEqualTo "" && {alive _target}) then {
    _name = name _target;
};
if (_name isEqualTo "") exitWith {
    [format ["<t color='#ffcc66'>%1</t>", LLSTRING(Msg_NoPersonRecord)], 3.3, player, 12] call ace_common_fnc_displayTextStructured;
};

switch (_interaction) do {
    case "id": {
        private _identityText = format [
            "<t size='1.1' color='#7fc8ff'>%1</t><br/>%2: %3",
            LLSTRING(Person_Identity),
            LLSTRING(Person_Name),
            _name
        ];
        private _recordId = _record getOrDefault ["id", ""];
        if (_recordId isNotEqualTo "") then {
            _identityText = _identityText + format ["<br/>%1: %2", LLSTRING(Person_Record), _recordId];
        };
        [
            _identityText,
            3.3,
            player,
            12
        ] call ace_common_fnc_displayTextStructured;
    };
    case "license": {
        private _hasLicense = _record getOrDefault ["drivingLicense", false];
        private _licenseText = if (_hasLicense) then {
            format ["<t color='#80d080'>%1</t>", LLSTRING(Person_Valid)]
        } else {
            format ["<t color='#ff4040'>%1</t>", LLSTRING(Person_NotValid)]
        };
        [
            format ["<t size='1.1' color='#7fc8ff'>%1</t><br/>%2: %3", LLSTRING(Person_DrivingLicense), _name, _licenseText],
            3.3,
            player,
            12
        ] call ace_common_fnc_displayTextStructured;
    };
};
