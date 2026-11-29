#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Marks the EMS response as complete without closing the police incident.
 *
 * Arguments: None
 * Return Value: None
 * Public: No
 */

if (GVAR(selectedDispatchIncident) isEqualTo "") exitWith {};
[QGVAR(dispatchRequestServer), [clientOwner, player, "completeEMS", GVAR(selectedDispatchIncident)]] call CBA_fnc_serverEvent;
[LLSTRING(Dispatch_EMSCompleteSent), "info"] call FUNC(setStatus);
