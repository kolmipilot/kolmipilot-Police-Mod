#include "..\script_component.hpp"

params [
    ["_success", false, [false]],
    ["_code", "", [""]]
];
TRACE_2("Zeus registration result received: success=%1 code=%2",_success,_code);
