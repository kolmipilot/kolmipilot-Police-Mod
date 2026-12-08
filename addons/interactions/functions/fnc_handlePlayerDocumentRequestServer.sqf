#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Validates a player document request and sends it to nearby players.
 *
 * Arguments:
 * 0: Sender owner ID <NUMBER>
 * 1: Requesting player <OBJECT>
 * 2: Unit showing a document <OBJECT>
 * 3: Document type <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_senderOwner", -1, [0]],
    ["_requester", objNull, [objNull]],
    ["_unit", objNull, [objNull]],
    ["_documentType", "", [""]]
];
if (
    !isServer
    || {_senderOwner <= 0}
    || {isNull _requester}
    || {!isPlayer _requester}
    || {owner _requester != _senderOwner}
    || {isNull _unit}
    || {!(_unit isKindOf "CAManBase")}
    || {!alive _unit}
    || {!([_unit] call ace_common_fnc_isPlayer)}
    || {
        !(
            _unit isEqualTo _requester
            || {(_unit getVariable ["bis_fnc_moduleRemoteControl_owner", objNull]) isEqualTo _requester}
        )
    }
    || {!(_documentType in ["id", "drivingLicense", "weaponLicense", "emsLicense", "policeBadge"])}
) exitWith {};

private _personId = _unit getVariable [QEGVAR(database,personId), ""];
private _record = if (_personId isEqualTo "") then {
    createHashMap
} else {
    ["persons", _personId] call EFUNC(database,getRecordServer)
};

private _hasDrivingLicense = _record getOrDefault [
    "drivingLicense",
    _unit getVariable [QEGVAR(database,drivingLicense), true]
];
if !(_hasDrivingLicense isEqualType true) then {
    _hasDrivingLicense = false;
};

private _hasWeaponLicense = _record getOrDefault [
    "gunLicense",
    _unit getVariable [QEGVAR(database,gunLicense), false]
];
if !(_hasWeaponLicense isEqualType true) then {
    _hasWeaponLicense = false;
};

private _isPolice = [_unit] call EFUNC(common,isPolice);
private _isEMS = [_unit] call EFUNC(common,isEMS);
private _canShowDocument = switch (_documentType) do {
    case "id": { true };
    case "drivingLicense": { _hasDrivingLicense };
    case "weaponLicense": { _hasWeaponLicense };
    case "emsLicense": { _isEMS };
    case "policeBadge": { _isPolice };
    default { false };
};
if (!_canShowDocument) exitWith {};

private _name = _record getOrDefault ["fullName", ""];
if !(_name isEqualType "" && _name isNotEqualTo "") then {
    _name = name _unit;
};
private _recordId = _record getOrDefault ["id", ""];
if !(_recordId isEqualType "") then {
    _recordId = "";
};

{
    [
        QGVAR(displayPlayerDocument),
        [_unit, _documentType, _name, _recordId],
        _x
    ] call CBA_fnc_targetEvent;
} forEach (allPlayers select {
    _x isNotEqualTo _requester
        && {alive _x}
        && {_x distance _unit <= 5}
});
