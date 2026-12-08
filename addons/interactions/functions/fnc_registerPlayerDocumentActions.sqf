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
        [(call FUNC(getPlayerDocumentUnit))] call ace_common_fnc_isPlayer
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
            private _documentUnit = call FUNC(getPlayerDocumentUnit);
            private _documentType = _params select 0;
            [
                _documentUnit,
                _documentType,
                name _documentUnit,
                _documentUnit getVariable [QEGVAR(database,personId), ""],
                true
            ] call FUNC(displayPlayerDocument);
            [QGVAR(playerDocumentRequestServer), [clientOwner, _player, _documentUnit, _documentType]] call CBA_fnc_serverEvent;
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
        [(call FUNC(getPlayerDocumentUnit))] call ace_common_fnc_isPlayer
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowDrivingLicenseAction),
    LLSTRING(Action_ShowDrivingLicense),
    "drivingLicense",
    {
        private _documentUnit = call FUNC(getPlayerDocumentUnit);
        [_documentUnit] call ace_common_fnc_isPlayer
            && {_documentUnit getVariable [QEGVAR(database,drivingLicense), true]}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowWeaponLicenseAction),
    LLSTRING(Action_ShowWeaponLicense),
    "weaponLicense",
    {
        private _documentUnit = call FUNC(getPlayerDocumentUnit);
        [_documentUnit] call ace_common_fnc_isPlayer
            && {_documentUnit getVariable [QEGVAR(database,gunLicense), false]}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowEmsLicenseAction),
    LLSTRING(Action_ShowEmsLicense),
    "emsLicense",
    {
        private _documentUnit = call FUNC(getPlayerDocumentUnit);
        [_documentUnit] call ace_common_fnc_isPlayer
            && {[_documentUnit] call EFUNC(common,isEMS)}
    }
] call _registerDocumentAction;

[
    QGVAR(playerShowPoliceBadgeAction),
    LLSTRING(Action_ShowPoliceBadge),
    "policeBadge",
    {
        private _documentUnit = call FUNC(getPlayerDocumentUnit);
        [_documentUnit] call ace_common_fnc_isPlayer
            && {[_documentUnit] call EFUNC(common,isPolice)}
    }
] call _registerDocumentAction;
