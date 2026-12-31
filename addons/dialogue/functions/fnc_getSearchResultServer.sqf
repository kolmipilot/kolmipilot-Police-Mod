#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lists what a person carries and checks for illegal or stolen items.
 *
 * Arguments:
 * 0: Person <OBJECT>
 *
 * Return Value:
 * [[[class, amount]], suspicious] <ARRAY>
 *
 * Public: No
 */

params ["_person"];
private _content = uniformItems _person + vestItems _person + backpackItems _person + (weapons _person);
private _counts = createHashMap;
{ _counts set [_x, (_counts getOrDefault [_x, 0]) + 1] } forEach _content;

private _isTheft = (_person getVariable [QEGVAR(interactions,scenario), ""]) isEqualTo "theft";
private _suspicious = handgunWeapon _person isNotEqualTo "" || {primaryWeapon _person isNotEqualTo ""};
private _items = [];
{
    _items pushBack [_x, _y];
    if (_isTheft || {(_x select [0, 13]) isEqualTo "kolmip_props_"}) then { _suspicious = true };
} forEach _counts;
[_items select [0, 15], _suspicious && {_items isNotEqualTo []}]
