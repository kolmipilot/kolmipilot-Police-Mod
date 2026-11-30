#include "..\script_component.hpp"

params [
    ["_success", false, [false]],
    ["_code", "", [""]]
];
TRACE_2("Zeus registration result received: success=%1 code=%2",_success,_code);
if (_success) exitWith {
    hint localize LSTRING(Zeus_RegistrationComplete);
};
if (_code isEqualTo "native_plate_missing") exitWith {
    hint localize LSTRING(Zeus_NativePlateMissing);
};
hint format ["%1 (%2)", localize LSTRING(Zeus_RegistrationFailed), _code];
