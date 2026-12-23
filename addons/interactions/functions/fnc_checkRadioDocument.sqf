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
        params ["_record", "_args", "_found"];
        _args params ["_officer", "_target", "_type"];
        if (_found || {!EGVAR(database,enableEncounterRegistration)}) exitWith {
            [_officer, _type, _record] call FUNC(showRadioDocument);
        };
        [
            _target,
            createHashMap,
            {
                params ["_result", "_args", "_success"];
                _args params ["_officer", "_type"];
                private _record = if (_success && {count _result >= 2}) then {
                    _result select 1
                } else {
                    createHashMap
                };
                [_officer, _type, _record] call FUNC(showRadioDocument);
            },
            [_officer, _type]
        ] call EFUNC(database,registerUnit);
    },
    [_officer, _target, _type]
] call EFUNC(database,getPersonByUnit);
