#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks vehicles near strips. Clients check the vehicle they drive, the server checks vehicles without a player driver. Stops when no strip is left.
 *
 * Arguments:
 * 0: Arguments <ARRAY>
 * 1: Handler ID <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["", "_handle"];

GVAR(activeSpikes) = GVAR(activeSpikes) select { !isNull _x };
if (GVAR(activeSpikes) isEqualTo []) exitWith {
    [_handle] call CBA_fnc_removePerFrameHandler;
    GVAR(monitorHandle) = -1;
};
if (!GVAR(enableSpikes)) exitWith {};

private _drivenVehicle = if (hasInterface) then { objectParent player } else { objNull };
if (!isNull _drivenVehicle && {driver _drivenVehicle isNotEqualTo player}) then {
    _drivenVehicle = objNull;
};
if (!isServer && {isNull _drivenVehicle}) exitWith {};

{
    private _spike = _x;
    if (alive _spike) then {
        private _vehicles = if (isServer) then {
            (_spike nearEntities ["Car", TRACK_DISTANCE]) select { !isPlayer driver _x }
        } else {
            []
        };
        if (!isNull _drivenVehicle && {_drivenVehicle isKindOf "Car"} && {_drivenVehicle distance2D _spike < TRACK_DISTANCE}) then {
            _vehicles pushBackUnique _drivenVehicle;
        };

        private _oldTracks = _spike getVariable [QGVAR(wheelTracks), []];
        private _newTracks = [];
        {
            private _vehicle = _x;
            private _oldIndex = _oldTracks findIf { (_x select 0) isEqualTo _vehicle };
            private _track = if (_oldIndex == -1) then {
                [_vehicle, [_vehicle] call FUNC(getWheels), []]
            } else {
                _oldTracks select _oldIndex
            };
            _newTracks pushBack _track;

            private _hitWheels = [_spike, _track] call FUNC(getCrossedWheels);
            if (alive _vehicle && {_hitWheels isNotEqualTo []}) then {
                private _damages = [_vehicle, _hitWheels, _track select 1] call FUNC(rollWheelDamage);
                [QGVAR(punctureWheels), [_vehicle, _damages], _vehicle] call CBA_fnc_targetEvent;
                if (isServer) then {
                    [_spike] call FUNC(onSpikeHitServer);
                } else {
                    [QGVAR(spikeHitServer), [player, _spike, _vehicle]] call EFUNC(common,sendServerRequest);
                };
            };
        } forEach _vehicles;

        _spike setVariable [QGVAR(wheelTracks), _newTracks];
    };
} forEach GVAR(activeSpikes);
