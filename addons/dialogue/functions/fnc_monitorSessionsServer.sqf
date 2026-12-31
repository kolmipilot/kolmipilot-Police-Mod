#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Ends conversations when a participant dies, leaves or walks away. Stops when no conversation is active.
 *
 * Arguments:
 * 0: Arguments <ARRAY>
 * 1: Handler ID <NUMBER>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["", "_handle"];
{
    private _session = GVAR(sessions) get _x;
    private _person = _session get "person";
    private _officer = _session get "officer";
    if (
        !alive _person
        || {!alive _officer}
        || {_person getVariable ["ace_isUnconscious", false]}
        || {_person getVariable [QEGVAR(interactions,escapeActive), false]}
        || {_person distance _officer > SESSION_DISTANCE}
    ) then {
        [_session, LSTRING(Msg_Interrupted)] call FUNC(endSessionServer);
    };
} forEach keys GVAR(sessions);

if (count GVAR(sessions) == 0) then {
    [_handle] call CBA_fnc_removePerFrameHandler;
    GVAR(monitorHandle) = -1;
};
