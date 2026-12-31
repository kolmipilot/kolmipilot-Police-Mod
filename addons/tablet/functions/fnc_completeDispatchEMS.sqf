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
[QGVAR(dispatchRequestServer), [player, "completeEMS", GVAR(selectedDispatchIncident)]] call EFUNC(common,sendServerRequest);
[LLSTRING(Dispatch_EMSCompleteSent), "info"] call FUNC(setStatus);
