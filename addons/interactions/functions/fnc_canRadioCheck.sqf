#include "..\script_component.hpp"
/*
 * Description: Checks whether an officer can request a civilian NPC's documents.
 * Arguments: 0: Officer <OBJECT>, 1: Civilian <OBJECT>, 2: Document type <STRING> (optional)
 * Return Value: Can check <BOOL>
 */

params [
    ["_officer", objNull, [objNull]],
    ["_target", objNull, [objNull]],
    ["_type", "", [""]]
];
GVAR(enableRadioCheck)
    && {!isNull _officer}
    && {isPlayer _officer}
    && {alive _officer}
    && {!(_officer getVariable ["ace_isUnconscious", false])}
    && {[_officer] call EFUNC(common,isPolice)}
    && {!isNull _target}
    && {_target isKindOf "CAManBase"}
    && {!(_target isKindOf "Animal")}
    && {!isPlayer _target}
    && {side group _target isEqualTo civilian}
    && {!([_target] call EFUNC(common,isPolice))}
    && {!([_target] call EFUNC(common,isEMS))}
    && {_officer distance _target <= 15}
    && {_type isEqualTo "" || {
        _type in ["id", "license"]
            && {[_target, _type] in (_officer getVariable [QGVAR(requestedDocuments), []])}
    }}
