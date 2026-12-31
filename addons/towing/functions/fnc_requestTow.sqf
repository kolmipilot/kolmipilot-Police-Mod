#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Shows the progress of the report and sends the request to the server.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Reason ID <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_vehicle", "_reasonId"];
[
    REPORT_TIME,
    [_vehicle, _reasonId],
    {
        (_this select 0) params ["_vehicle", "_reasonId"];
        [QGVAR(tow), [player, _vehicle, _reasonId]] call EFUNC(common,sendServerRequest);
    },
    {},
    LLSTRING(Progress_Report),
    {
        (_this select 0) params ["_vehicle"];
        [player, _vehicle] call FUNC(canTow)
    }
] call ace_common_fnc_progressBar;
