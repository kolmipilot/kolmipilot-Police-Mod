#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Validates the create form and submits a dispatch or police incident.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};
private _title = ctrlText (_display displayCtrl IDC_TABLET_MODAL_DISPATCH_TITLE);
private _description = ctrlText (_display displayCtrl IDC_TABLET_MODAL_DISPATCH_DESC);
private _xText = ctrlText (_display displayCtrl IDC_TABLET_MODAL_DISPATCH_X);
private _yText = ctrlText (_display displayCtrl IDC_TABLET_MODAL_DISPATCH_Y);
if (count _title < 3 || {count _description < 3} || {_xText isEqualTo ""} || {_yText isEqualTo ""}) exitWith {
    [LLSTRING(Dispatch_ValidationRequired), "error"] call FUNC(setStatus);
};
private _isCoordinate = {
    params [["_text", "", [""]]];
    private _characters = toArray _text;
    _characters isNotEqualTo [] && {
        (_characters findIf {_x < 48 || {_x > 57}}) < 0
    }
};
if (!([_xText] call _isCoordinate) || {!([_yText] call _isCoordinate)}) exitWith {
    [LLSTRING(Dispatch_ValidationLocation), "error"] call FUNC(setStatus);
};
private _position = [parseNumber _xText, parseNumber _yText, 0];
if (
    (_position select 0) < 0
    || {(_position select 1) < 0}
    || {(_position select 0) > worldSize}
    || {(_position select 1) > worldSize}
) exitWith {
    [LLSTRING(Dispatch_ValidationLocation), "error"] call FUNC(setStatus);
};
TRACE_1("Submitting dispatch incident with title: %1",_title);
TRACE_2("Dispatch incident description and position: %1 | %2",_description,_position);
[LLSTRING(Dispatch_CreateSent), "info"] call FUNC(setStatus);
[
    QGVAR(dispatchRequestServer),
    [
        clientOwner,
        player,
        "create",
        createHashMapFromArray [
            ["title", _title],
            ["description", _description],
            ["position", _position]
        ]
    ]
] call CBA_fnc_serverEvent;
