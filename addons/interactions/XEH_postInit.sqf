#include "script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"

if (isServer) then {
    [QGVAR(encounterRequest), {
        call FUNC(handleEncounterRequestServer);
    }] call CBA_fnc_addEventHandler;
};

[QGVAR(applyEncounterAction), {
    call FUNC(applyEncounterAction);
}] call CBA_fnc_addEventHandler;

if (hasInterface) then {
    private _personIdAction = [
        QGVAR(personIdAction),
        LLSTRING(Action_CheckId),
        "",
        {
            params ["_target"];
            [_target, "id"] call FUNC(interactWithPerson);
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "CAManBase") && _target isNotEqualTo _player && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 0, ["ACE_MainActions"], _personIdAction, true] call ace_interact_menu_fnc_addActionToClass;

    private _personLicenseAction = [
        QGVAR(personLicenseAction),
        LLSTRING(Action_CheckLicense),
        "",
        {
            params ["_target"];
            [_target, "license"] call FUNC(interactWithPerson);
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "CAManBase") && _target isNotEqualTo _player && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 0, ["ACE_MainActions"], _personLicenseAction, true] call ace_interact_menu_fnc_addActionToClass;

    private _personPurposeAction = [
        QGVAR(personPurposeAction),
        LLSTRING(Action_AskPurpose),
        "",
        {
            params ["_target"];
            [_target, "purpose"] call FUNC(interactWithPerson);
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "CAManBase") && _target isNotEqualTo _player && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 0, ["ACE_MainActions"], _personPurposeAction, true] call ace_interact_menu_fnc_addActionToClass;

    private _personArrestAction = [
        QGVAR(personArrestAction),
        LLSTRING(Action_Arrest),
        "",
        {
            params ["_target", "_player"];
            [QGVAR(encounterRequest), [clientOwner, _player, _target, "arrest"]] call CBA_fnc_serverEvent;
        },
        {
            params ["_target", "_player"];
            private _person = if (_target isKindOf "CAManBase") then {
                _target
            } else {
                driver _target
            };
            !isNull _person
                && {_person isKindOf "CAManBase"}
                && {!(_person isKindOf "Animal")}
                && {!isPlayer _person}
                && {!(_person getVariable [QGVAR(escapeActive), false])}
                && {!(_person getVariable [QGVAR(surrenderedForPolice), false])}
                && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 0, ["ACE_MainActions"], _personArrestAction, true] call ace_interact_menu_fnc_addActionToClass;
    {
        [_x, 0, ["ACE_MainActions"], _personArrestAction, true] call ace_interact_menu_fnc_addActionToClass;
    } forEach ["LandVehicle", "Air", "Ship"];

    private _personReleaseAction = [
        QGVAR(personReleaseAction),
        LLSTRING(Action_ReleasePerson),
        "",
        {
            params ["_target", "_player"];
            [QGVAR(encounterRequest), [clientOwner, _player, _target, "release"]] call CBA_fnc_serverEvent;
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "CAManBase")
                && {!isPlayer _target}
                && {_target getVariable [QGVAR(stoppedForPolice), false]}
                && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 0, ["ACE_MainActions"], _personReleaseAction, true] call ace_interact_menu_fnc_addActionToClass;

    private _vehicleReleaseAction = [
        QGVAR(vehicleReleaseAction),
        LLSTRING(Action_ReleaseVehicle),
        "",
        {
            params ["_target", "_player"];
            [QGVAR(encounterRequest), [clientOwner, _player, _target, "release"]] call CBA_fnc_serverEvent;
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "AllVehicles")
                && {!(_target isKindOf "CAManBase")}
                && {_target getVariable [QGVAR(stoppedForPolice), false]}
                && {[_player] call FUNC(canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    {
        [_x, 0, ["ACE_MainActions"], _vehicleReleaseAction, true] call ace_interact_menu_fnc_addActionToClass;
    } forEach ["LandVehicle", "Air", "Ship"];

    [player, player] call FUNC(attachTakedownAction);
    player addEventHandler ["GetInMan", {
        params ["_unit", "_role", "_vehicle"];
        [_unit, _vehicle] call FUNC(attachTakedownAction);
    }];
    player addEventHandler ["GetOutMan", {
        params ["_unit"];
        [_unit, _unit] call FUNC(attachTakedownAction);
    }];
    addMissionEventHandler ["EntityRespawned", {
        params ["_newUnit", "_oldUnit"];
        if (!local _newUnit || {!isPlayer _newUnit}) exitWith {};
        private _oldHost = _oldUnit getVariable [QGVAR(takedownActionHost), objNull];
        private _oldActionId = _oldUnit getVariable [QGVAR(takedownActionId), -1];
        if (!isNull _oldHost && _oldActionId >= 0) then {
            _oldHost removeAction _oldActionId;
        };
        [_newUnit, _newUnit] call FUNC(attachTakedownAction);
    }];

    [
        QUOTE(MOD_NAME),
        QGVAR(stopTargetKey),
        [LLSTRING(Key_StopTarget), LLSTRING(Key_StopTarget_Tooltip)],
        {
            if ([player] call FUNC(canUsePoliceActions)) then {
                [player] call FUNC(stopClosestTarget);
                true
            } else {
                false
            };
        },
        "",
        [DIK_S, [true, true, false]]
    ] call CBA_fnc_addKeybind;

    if (GVAR(hideWeaponOnDismount)) then {
        player addEventHandler ["GetOutMan", {
            params ["_unit", "_role", "_vehicle", "_turret"];

            [{
                params ["_unit"];
                isNull objectParent _unit && { (animationState _unit) find "getout" == -1 }
            },
            {
                params ["_unit"];
                [{
                    params ["_unit"];
                    if (currentWeapon _unit != "") then {
                        if (!isNil "ace_weaponselect_fnc_putWeaponAway") then {
                            [_unit] call ace_weaponselect_fnc_putWeaponAway;
                        } else {
                            _unit action ["SwitchWeapon", _unit, _unit, 299];
                        };
                    };
                },
                [_unit],
                0.2
                ] call CBA_fnc_waitAndExecute;
            },
            [_unit],
            5 // Timeout 5 sekund na wypadek zablokowania animacji
            ] call CBA_fnc_waitUntilAndExecute;
        }];
    };
};
