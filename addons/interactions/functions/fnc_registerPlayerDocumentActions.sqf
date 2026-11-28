#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Registers self-interaction actions for player identity documents.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _categoryAction = [
    QGVAR(playerDocumentsCategory),
    LLSTRING(Action_ShowDocuments),
    "",
    {},
    {
        params ["_target", "_player"];
        isPlayer _player
    }
] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions"], _categoryAction, true] call ace_interact_menu_fnc_addActionToClass;

private _registerDocumentAction = {
    params [
        ["_actionId", "", [""]],
        ["_actionLabel", "", [""]],
        ["_documentType", "", [""]],
        ["_condition", {}, [{}]]
    ];

    private _action = [
        _actionId,
        _actionLabel,
        "",
        {
            params ["_target", "_player", "_params"];
            private _documentType = _params select 0;
            [
                _player,
                _documentType,
                name _player,
                _player getVariable [QEGVAR(database,personId), ""],
                true
            ] call FUNC(displayPlayerDocument);
            [QGVAR(playerDocumentRequestServer), [clientOwner, _player, _documentType]] call CBA_fnc_serverEvent;
        },
        _condition,
        {},
        [_documentType]
    ] call ace_interact_menu_fnc_createAction;

    [
        "CAManBase",
        1,
        ["ACE_SelfActions", QGVAR(playerDocumentsCategory)],
        _action,
        true
    ] call ace_interact_menu_fnc_addActionToClass;
};

[
    QGVAR(playerShowIdAction),
    LLSTRING(Action_ShowId),
    "id",
    {
        params ["_target", "_player"];
        isPlayer _player
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowDrivingLicenseAction),
    LLSTRING(Action_ShowDrivingLicense),
    "drivingLicense",
    {
        params ["_target", "_player"];
        isPlayer _player && {_player getVariable [QEGVAR(database,drivingLicense), true]}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowWeaponLicenseAction),
    LLSTRING(Action_ShowWeaponLicense),
    "weaponLicense",
    {
        params ["_target", "_player"];
        isPlayer _player && {_player getVariable [QEGVAR(database,gunLicense), false]}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowEmsLicenseAction),
    LLSTRING(Action_ShowEmsLicense),
    "emsLicense",
    {
        params ["_target", "_player"];
        isPlayer _player && {[_player] call EFUNC(common,isEMS)}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowPoliceBadgeAction),
    LLSTRING(Action_ShowPoliceBadge),
    "policeBadge",
    {
        params ["_target", "_player"];
        isPlayer _player && {[_player] call EFUNC(common,isPolice)}
    }
] call _registerDocumentAction;
