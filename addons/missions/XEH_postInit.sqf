#include "script_component.hpp"

if (isServer) then {
    call FUNC(initServer);
};

[QGVAR(playGesture), {
    params ["_unit", "_gesture"];
    _unit playActionNow _gesture;
}] call CBA_fnc_addEventHandler;

[QGVAR(activateGangMember), {
    params ["_unit"];
    _unit allowDamage true;
    _unit enableAI "PATH";
}] call CBA_fnc_addEventHandler;

[QGVAR(applyIdentity), {
    params ["_unit", "_face", "_speaker"];
    if (isNull _unit) exitWith {};
    if (_face isNotEqualTo "") then { _unit setFace _face };
    if (_speaker isNotEqualTo "") then { _unit setSpeaker _speaker };
}] call CBA_fnc_addEventHandler;
