#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Displays a targeted notification for a newly assigned dispatcher incident.
 *
 * Arguments:
 * 0: Incident ID <STRING>
 * 1: Incident title <STRING>
 * 2: Incident description <STRING>
 * 3: Notification type <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [
    ["_incidentId", "", [""]],
    ["_title", "", [""]],
    ["_description", "", [""]],
    ["_notificationType", "assigned", [""]]
];
if (!hasInterface) exitWith {};
private _message = if (_notificationType isEqualTo "ems_requested") then {
    LLSTRING(Dispatch_Notification_EMSRequested)
} else {
    LLSTRING(Dispatch_Notification_Assigned)
};
private _incident = createHashMapFromArray [["title", _title], ["description", _description]];
[_incident] call FUNC(localizeIncident);
systemChat format [_message, _incident get "title", _incident get "description"];
