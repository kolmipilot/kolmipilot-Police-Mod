#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Returns alive human player police officers from the server-side kolmip_common
 *              police registry without scanning all mission units.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Eligible online police player units <ARRAY>
 *
 * Public: No
 */

if (!isServer) exitWith { [] };

private _policeUnits = missionNamespace getVariable [QEGVAR(common,policeUnits), []];
private _onlinePolice = _policeUnits select {
    !isNull _x
    && {alive _x}
    && {!(_x isKindOf "HeadlessClient_F")}
    && {!(_x isKindOf "VirtualMan_F")}
    && {isPlayer _x || {!isMultiplayer && {_x isEqualTo player}}}
};

_onlinePolice
