#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Description: Requests the server's current dispatch incident and assignable-unit snapshot.
 *
 * Arguments:
 * 0: "all" to include old completed incidents <STRING> (Default: "")
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_scope", "", [""]]];
if (!hasInterface || {isNull player}) exitWith {};
[QGVAR(dispatchRequestServer), [player, "sync", _scope]] call EFUNC(common,sendServerRequest);
