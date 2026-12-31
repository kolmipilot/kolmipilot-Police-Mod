#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds a charge to a person's record.
 *
 * Arguments:
 * 0: Person ID <STRING>
 * 1: Title, text or stringtable key <STRING>
 * 2: Notes <STRING>
 * 3: Severity 1-5 <NUMBER>
 * 4: Officer name <STRING>
 *
 * Return Value:
 * [Success, updated record] <ARRAY>
 *
 * Public: No
 */

params [
    ["_personId", "", [""]],
    ["_title", "", [""]],
    ["_notes", "", [""]],
    ["_severity", 1, [0]],
    ["_officerName", "", [""]]
];
if (!isServer) exitWith { [false, createHashMap] };

private _record = ["persons", _personId] call FUNC(getRecordServer);
if (count _record == 0 || {_record getOrDefault ["isImprisoned", false]}) exitWith { [false, createHashMap] };

private _crimes = _record getOrDefault ["criminalRecord", []];
_crimes pushBack createHashMapFromArray [
    ["id", format ["CR_%1_%2", _personId, count _crimes + 1]],
    ["title", _title],
    ["notes", _notes],
    ["severity", (round _severity) max 1 min 5],
    ["officer", _officerName],
    ["date", call FUNC(getDateText)]
];
["persons", _personId, createHashMapFromArray [["criminalRecord", _crimes]], true] call FUNC(patchRecordServer)
