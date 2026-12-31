#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Highlights the segment under the mouse and shows its weapon in the middle of the wheel.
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
private _segmentCount = _display getVariable [QGVAR(segmentCount), 0];
if (_segmentCount == 0) exitWith {};

getMousePosition params ["_mouseX", "_mouseY"];
private _x = (_mouseX - safeZoneX - safeZoneW / 2) / RADIAL_SIZE_W;
private _y = (_mouseY - safeZoneY - safeZoneH / 2) / RADIAL_SIZE_H;
private _distance = sqrt (_x * _x + _y * _y);
private _weapons = uiNamespace getVariable [QGVAR(displayWeapons), []];

private _segment = -1;
if (_distance > RADIAL_INNER_RADIUS && _distance < RADIAL_OUTER_RADIUS) then {
    private _step = 360 / _segmentCount;
    _segment = floor (((_x atan2 -_y) + 360 + _step / 2) mod 360 / _step);
    if (_segment >= count _weapons) then { _segment = -1 };
};
if (_segment == (_display getVariable [QGVAR(selectedSegment), -2])) exitWith {};
_display setVariable [QGVAR(selectedSegment), _segment];

private _highlight = _display displayCtrl IDC_RADIAL_HIGHLIGHT;
private _picture = _display displayCtrl IDC_RADIAL_PICTURE;
private _glow = _display displayCtrl IDC_RADIAL_GLOW;
private _title = LLSTRING(Radial_Title);
private _hint = [LLSTRING(Radial_Point), LLSTRING(Radial_Empty)] select (_weapons isEqualTo []);
private _textY = -0.035;
if (_segment == -1) then {
    _highlight ctrlSetText "";
    _picture ctrlSetText "";
    _glow ctrlSetText "";
} else {
    private _weaponClass = _weapons select _segment;
    _highlight ctrlSetText format [QPATHTOF(data\highlight_%1_ca.paa), _segmentCount];
    _highlight ctrlSetAngle [_segment * 360 / _segmentCount, 0.5, 0.5];
    _glow ctrlSetText QPATHTOF(data\glow_ca.paa);
    _picture ctrlSetText getText (configFile >> "CfgWeapons" >> _weaponClass >> "picture");
    _title = [_weaponClass] call FUNC(getRadialName);
    _hint = [LLSTRING(Radial_ClickToEquip), LLSTRING(Radial_InHand)] select (_weaponClass isEqualTo currentWeapon player);
    _textY = 0.005;
};

private _text = _display displayCtrl IDC_RADIAL_TEXT;
_text ctrlSetPositionY (safeZoneY + safeZoneH / 2 + _textY * RADIAL_SIZE_H);
_text ctrlCommit 0;
_text ctrlSetStructuredText parseText format [
    "<t font='RobotoCondensedBold' size='1.25'>%1</t><br/><t color='#c3d0db' size='0.9'>%2</t>",
    _title,
    _hint
];
