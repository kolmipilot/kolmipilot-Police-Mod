#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"
/*
 * Author: kolmipilot
 * Description: Requests EMS support for the selected incident.
 *
 * Arguments: None
 * Return Value: None
 * Public: No
 */

if (GVAR(selectedDispatchIncident) isEqualTo "") exitWith {};
[QGVAR(dispatchRequestServer), [player, "requestEMS", GVAR(selectedDispatchIncident)]] call EFUNC(common,sendServerRequest);
[LLSTRING(Dispatch_EMSRequestSent), "info"] call FUNC(setStatus);
