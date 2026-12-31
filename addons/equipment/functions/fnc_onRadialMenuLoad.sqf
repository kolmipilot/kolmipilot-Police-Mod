#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Fills the equipment wheel with the carried weapons.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display || {isNull player}) exitWith {};

{ ctrlDelete _x } forEach (_display getVariable [QGVAR(segmentControls), []]);

private _weaponClasses = ([player] call FUNC(getRadialWeapons)) apply { _x select 0 };
private _weaponCount = count _weaponClasses;
// The last segment shows how many weapons did not fit.
private _displayCount = [_weaponCount, RADIAL_MAX_SEGMENTS - 1] select (_weaponCount > RADIAL_MAX_SEGMENTS);
private _segmentCount = (_weaponCount max 1) min RADIAL_MAX_SEGMENTS;
TRACE_3("Refreshing radial menu: weapons=%1 shown=%2 segments=%3",_weaponClasses,_displayCount,_segmentCount);

private _centerX = safeZoneX + safeZoneW / 2;
private _centerY = safeZoneY + safeZoneH / 2;
private _controls = [];
private _fnc_create = {
    params ["_class", "_position"];
    private _control = _display ctrlCreate [_class, -1];
    _control ctrlSetPosition _position;
    _control ctrlCommit 0;
    _controls pushBack _control;
    _control
};

private _step = 360 / _segmentCount;
for "_index" from 0 to (_segmentCount - 1) do {
    // The first segment is at the top. Its borders are half a segment away.
    if (_segmentCount > 1) then {
        private _separator = [QGVAR(RadialPicture), [
            _centerX - RADIAL_SIZE_W / 2, _centerY - RADIAL_SIZE_H / 2, RADIAL_SIZE_W, RADIAL_SIZE_H
        ]] call _fnc_create;
        _separator ctrlSetText QPATHTOF(data\separator_ca.paa);
        _separator ctrlSetAngle [(_index + 0.5) * _step, 0.5, 0.5];
    };

    private _x = _centerX + 0.372 * sin (_index * _step) * RADIAL_SIZE_W;
    private _y = _centerY - 0.372 * cos (_index * _step) * RADIAL_SIZE_H;
    private _label = "";
    if (_index < _displayCount) then {
        private _weaponClass = _weaponClasses select _index;
        private _icon = [QGVAR(RadialPicture), [
            _x - 0.090 * RADIAL_SIZE_W, _y - 0.063 * RADIAL_SIZE_H, 0.180 * RADIAL_SIZE_W, 0.090 * RADIAL_SIZE_H
        ]] call _fnc_create;
        _icon ctrlSetText ([_weaponClass] call FUNC(getRadialIcon));
        if (_weaponClass isEqualTo currentWeapon player) then {
            _icon ctrlSetTextColor [0.55, 0.80, 1, 1];
        };
        _label = [_weaponClass] call FUNC(getRadialName);
    } else {
        if (_index == RADIAL_MAX_SEGMENTS - 1) then {
            _label = format [LLSTRING(Radial_More), _weaponCount - _displayCount];
        };
    };
    if (_label isNotEqualTo "") then {
        private _text = [QGVAR(RadialLabel), [
            _x - 0.095 * RADIAL_SIZE_W, _y + 0.030 * RADIAL_SIZE_H, 0.190 * RADIAL_SIZE_W, 0.065 * RADIAL_SIZE_H
        ]] call _fnc_create;
        _text ctrlSetStructuredText parseText _label;
    };
};

_display setVariable [QGVAR(segmentControls), _controls];
_display setVariable [QGVAR(segmentCount), _segmentCount];
_display setVariable [QGVAR(selectedSegment), -2];
uiNamespace setVariable [QGVAR(displayWeapons), _weaponClasses select [0, _displayCount]];
[_display] call FUNC(updateRadialSelection);
