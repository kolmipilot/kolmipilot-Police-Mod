#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks if an officer can start a conversation with a person.
 *
 * Arguments:
 * 0: Officer <OBJECT>
 * 1: Person <OBJECT>
 *
 * Return Value:
 * Can talk <BOOL>
 *
 * Public: No
 */

params ["_officer", "_person"];
alive _person
    && {_person isKindOf "CAManBase"}
    && {!(_person isKindOf "Animal")}
    && {!isPlayer _person}
    && {lifeState _person isNotEqualTo "INCAPACITATED"}
    && {!(_person getVariable ["ace_isUnconscious", false])}
    && {!(_person getVariable [QEGVAR(interactions,escapeActive), false])}
    && {!([_person] call EFUNC(common,isPolice))}
    && {_officer distance _person <= TALK_DISTANCE}
    && {[_officer] call EFUNC(interactions,canUsePoliceActions)}
