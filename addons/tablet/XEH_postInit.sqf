#include "script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"

if (isServer) then {
    [QGVAR(zeusRegistrationRequest), {
        params ["_senderOwner", "_unit", "_action", "_data"];
        [_senderOwner, _unit, _action, _data] call FUNC(handleZeusRegistrationServer);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchRequestServer), {
        params ["_senderOwner", "_unit", "_action", "_data"];
        [_senderOwner, _unit, _action, _data] call FUNC(handleDispatchRequestServer);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(prisonRequest), {
        params ["_senderOwner", "_unit", "_personId"];
        [_senderOwner, _unit, _personId] call FUNC(handlePrisonRequestServer);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(prisonMoveResult), {
        params ["_senderOwner", "_ticketId", "_unit", "_success"];
        [_senderOwner, _ticketId, _unit, _success] call FUNC(handlePrisonMoveResultServer);
    }] call CBA_fnc_addEventHandler;

    [QEGVAR(database,personRoleChanged), {
        params ["_unit"];
        if (!isNull _unit && {isPlayer _unit}) then {
            if (([_unit] call EFUNC(common,isPolice)) || {[_unit] call EFUNC(common,isEMS)} || {[_unit] call EFUNC(database,isDispatcher)}) then {
                [_unit] call FUNC(syncDispatchServer);
            } else {
                [QGVAR(dispatchSync), [[], []], _unit] call CBA_fnc_targetEvent;
            };
        };
    }] call CBA_fnc_addEventHandler;
};

if (!isServer) then {
    [QGVAR(prisonTeleport), {
        params ["_ticketId", "_unit", "_position"];
        private _success = !isNull _unit && {local _unit} && {alive _unit};
        if (_success) then {
            if (!isNull objectParent _unit) then {
                moveOut _unit;
            };
            _unit setPosATL _position;
        };
        [QGVAR(prisonMoveResult), [clientOwner, _ticketId, _unit, _success]] call CBA_fnc_serverEvent;
    }] call CBA_fnc_addEventHandler;
};

if (hasInterface) then {
    [QGVAR(prisonResponse), {
        params ["_success", "_code", "_personId"];
        [_success, _code, _personId] call FUNC(handlePrisonResponse);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(zeusRegistrationResponse), {
        call FUNC(handleZeusRegistrationResponse);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchSync), {
        params ["_incidents", "_roster"];
        [_incidents, _roster] call FUNC(receiveDispatchSync);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchUpdate), {
        params ["_incident"];
        [_incident] call FUNC(receiveDispatchUpdate);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchNotification), {
        call FUNC(handleDispatchNotification);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchResponse), {
        call FUNC(handleDispatchResponse);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchStartTask), {
        params ["_incident"];
        [_incident] call FUNC(createDispatchTask);
    }] call CBA_fnc_addEventHandler;

    [QGVAR(dispatchCompleteTask), {
        params ["_incidentId"];
        private _tasks = player getVariable [QGVAR(dispatchTasks), createHashMap];
        private _task = _tasks getOrDefault [_incidentId, taskNull];
        if (!isNull _task) then {
            _task setTaskState "Succeeded";
        };
    }] call CBA_fnc_addEventHandler;

    [QEGVAR(database,personRoleChanged), {
        params ["_unit"];
        if (
            !isNull _unit
            && {_unit isEqualTo player}
            && {([_unit] call EFUNC(common,isPolice)) || {[_unit] call EFUNC(common,isEMS)} || {[_unit] call EFUNC(database,isDispatcher)}}
        ) then {
            call FUNC(requestDispatchSync);
        };
    }] call CBA_fnc_addEventHandler;

    [] spawn {
        waitUntil {
            uiSleep 0.25;
            !isNull player
        };
        uiSleep 3;
        if (([player] call EFUNC(common,isPolice)) || {[player] call EFUNC(common,isEMS)} || {[player] call EFUNC(database,isDispatcher)}) then {
            call FUNC(requestDispatchSync);
        };
    };

    // Listen for database changes to update tablet in real-time
    [QEGVAR(database,recordChanged), {
        params ["_tableName", "_recordId", "_action"];
        [_tableName, _recordId, _action] call FUNC(onRecordChanged);
    }] call CBA_fnc_addEventHandler;

    [QEGVAR(interactions,showEncounterVehicleRecord), {
        params ["_record"];
        [_record] call FUNC(showEncounterVehicle);
    }] call CBA_fnc_addEventHandler;

    // ACE Self Action to open police tablet
    private _openTabletAction = [
        QGVAR(openTabletAction),
        LLSTRING(Action_Open),
        "\z\kolmip\addons\tablet\data\tablet_icon_ca.paa",
        {
            [player] call FUNC(openTablet);
        },
        {
            [player] call FUNC(canOpenTablet);
        },
        {},
        [],
        [0, 0, 0],
        2
    ] call ace_interact_menu_fnc_createAction;

    ["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _openTabletAction, true] call ace_interact_menu_fnc_addActionToClass;

    private _vehicleCheckAction = [
        QGVAR(vehicleCheckAction),
        LLSTRING(Action_CheckVehicle),
        "",
        {
            params ["_target"];
            [_target] call FUNC(checkVehicle);
        },
        {
            params ["_target", "_player"];
            (_target isKindOf "AllVehicles") && {!(_target isKindOf "CAManBase")} && {[_player] call EFUNC(interactions,canUsePoliceActions)}
        }
    ] call ace_interact_menu_fnc_createAction;
    {
        [_x, 0, ["ACE_MainActions"], _vehicleCheckAction, true] call ace_interact_menu_fnc_addActionToClass;
    } forEach ["LandVehicle", "Air", "Ship"];

    [
        LLSTRING(Action_Open),
        {
            [player] call FUNC(openTablet);
        },
        nil,
        1.5,
        false,
        true,
        "",
        "[player] call " + QFUNC(canOpenTablet)
    ] call CBA_fnc_addPlayerAction;

    // CBA Keybinding (Default: Ctrl + T)
    [
        QUOTE(MOD_NAME),
        QGVAR(openKey),
        [LLSTRING(Key_Open), LLSTRING(Key_Open_Tooltip)],
        {
            if ([player] call FUNC(canOpenTablet)) then {
                [player] call FUNC(openTablet);
                true
            } else {
                false
            };
        },
        "",
        [DIK_T, [false, true, false]]
    ] call CBA_fnc_addKeybind;

};
