#include "..\script_component.hpp"
/*
 * Description: Looks up a requested civilian document using the person database.
 * Arguments: 0: Officer <OBJECT>, 1: Civilian <OBJECT>, 2: Type <STRING>
 * Return Value: None
 */

params [
    ["_officer", objNull, [objNull]],
    ["_target", objNull, [objNull]],
    ["_type", "", [""]]
];
if (!(_type in ["id", "license"]) || {!([_officer, _target, _type] call FUNC(canRadioCheck))}) exitWith {};

[
    _target,
    {
        params ["_result", "_args", "_success"];
        _args params ["_officer", "_type"];
        [_officer, _type, [createHashMap, _result select 1] select _success] call FUNC(showRadioDocument);
    },
    [_officer, _type]
] call EFUNC(database,registerUnit);
