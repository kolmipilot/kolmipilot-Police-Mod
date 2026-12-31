#include "script_component.hpp"

if (isServer) then {
    [QGVAR(tow), LINKFUNC(handleTowRequestServer)] call EFUNC(common,addRequestHandler);
    [QGVAR(release), LINKFUNC(handleReleaseRequestServer)] call EFUNC(common,addRequestHandler);
};

// The lock command needs the machine that owns the vehicle.
[QGVAR(setLock), {
    params ["_vehicle", "_lock"];
    _vehicle lock _lock;
}] call CBA_fnc_addEventHandler;

if (hasInterface) then {
    [QGVAR(message), {
        params ["_key", ["_arguments", []]];
        private _text = format ([localize _key] + (_arguments apply { if ((_x select [0, 4]) isEqualTo "STR_") then { localize _x } else { _x } }));
        [_text, 3, player, 14] call ace_common_fnc_displayTextStructured;
    }] call CBA_fnc_addEventHandler;
    call FUNC(registerActions);
};
