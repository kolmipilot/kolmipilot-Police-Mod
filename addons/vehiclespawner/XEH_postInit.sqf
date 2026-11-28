#include "script_component.hpp"

[QGVAR(addTerminalAction), {
    call FUNC(addTerminalAction);
}] call CBA_fnc_addEventHandler;

if (isServer) then {
    [QGVAR(spawnRequestServer), {
        call FUNC(handleSpawnRequestServer);
    }] call CBA_fnc_addEventHandler;
};
