#include "..\script_component.hpp"
#include "..\UI\defineRes.hpp"

private _display = findDisplay IDD_ZEUS_INCIDENT;
if (isNull _display) exitWith {};
private _title = ctrlText (_display displayCtrl IDC_ZEUS_INCIDENT_TITLE);
private _description = ctrlText (_display displayCtrl IDC_ZEUS_INCIDENT_DESCRIPTION);
private _position = uiNamespace getVariable [QGVAR(zeusIncidentPosition), []];
if (
    count _title < 3 || {count _title > 80}
    || {count _description < 3} || {count _description > 700}
    || {count _position < 2}
) exitWith {
    hint localize LSTRING(Dispatch_ValidationRequired);
};

[
    QGVAR(dispatchRequestServer),
    [
        clientOwner,
        player,
        "createZeus",
        createHashMapFromArray [
            ["title", _title],
            ["description", _description],
            ["position", _position]
        ]
    ]
] call CBA_fnc_serverEvent;
closeDialog 0;
