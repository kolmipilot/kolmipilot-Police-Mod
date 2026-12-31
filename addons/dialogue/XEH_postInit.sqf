#include "script_component.hpp"

if (isServer) then {
    {
        _x call EFUNC(common,addRequestHandler);
    } forEach [
        [QGVAR(start), LINKFUNC(startSessionServer)],
        [QGVAR(choose), LINKFUNC(handleChoiceServer)],
        [QGVAR(close), LINKFUNC(handleCloseServer)]
    ];
    addMissionEventHandler ["EntityKilled", { call FUNC(onEntityKilledServer) }];
};

[QGVAR(faceOfficer), {
    params ["_person", "_officer"];
    _person doWatch _officer;
}] call CBA_fnc_addEventHandler;

if (hasInterface) then {
    [QGVAR(update), LINKFUNC(receiveUpdate)] call CBA_fnc_addEventHandler;
    [QGVAR(closed), LINKFUNC(receiveClosed)] call CBA_fnc_addEventHandler;
    [QGVAR(overhead), LINKFUNC(showOverheadText)] call CBA_fnc_addEventHandler;
    call FUNC(registerActions);
};
