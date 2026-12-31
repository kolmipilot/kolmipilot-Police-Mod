#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Tells the units that they were assigned to the incident.
 *
 * Arguments:
 * 0: Person record IDs <ARRAY>
 * 1: Incident <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_personIds", "_incident"];
{
    private _assignedUnit = [_x] call FUNC(getDispatchUnitServer);
    if (!isNull _assignedUnit) then {
        [
            QGVAR(dispatchNotification),
            [_incident getOrDefault ["id", ""], _incident getOrDefault ["title", ""], _incident getOrDefault ["description", ""], "assigned"],
            _assignedUnit
        ] call CBA_fnc_targetEvent;
    };
} forEach _personIds;
