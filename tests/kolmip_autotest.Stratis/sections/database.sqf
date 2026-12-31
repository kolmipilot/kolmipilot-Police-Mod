// Works through the public client functions, so the network path is checked too.
private _unit = [T_base getPos [6, T_heading], [["compliance", 100], ["stress", 0]]] call T_civilian;
T_result = nil;
[{ [_this select 0, { T_result = _this }] call kolmip_database_fnc_registerUnit }, [_unit]] call T_do;
["person is registered by the server", [{ !isNil "T_result" }, 10] call T_wait && {T_result select 2}] call T_check;
private _personId = if (isNil "T_result") then { "" } else { T_result select 0 select 0 };
["registered person has an ID", _personId isNotEqualTo "", _personId] call T_check;

T_result = nil;
[{ [_this select 0, true, "Test"] call kolmip_database_fnc_setWantedStatus }, [_personId]] call T_do;
uiSleep 1;
[{ ["persons", _this select 0, { T_result = _this }] call kolmip_database_fnc_getRecord }, [_personId]] call T_do;
["warrant is saved", [{ !isNil "T_result" }, 10] call T_wait && {(T_result select 0) getOrDefault ["isWanted", false]}] call T_check;

// A client must not be able to change its role or other protected fields.
T_result = nil;
[{
    ["persons", _this select 0, createHashMapFromArray [["isPolice", true]], { T_result = _this }] call kolmip_database_fnc_patchRecord
}, [_personId]] call T_do;
["protected field is refused", [{ !isNil "T_result" }, 10] call T_wait && {!(T_result select 2)}] call T_check;

T_result = nil;
[{ [_this select 0, "Test charge", "note", 2, { T_result = _this }] call kolmip_database_fnc_addCrime }, [_personId]] call T_do;
["charge is saved", [{ !isNil "T_result" }, 10] call T_wait && {T_result select 2}] call T_check;

private _times = [{
    for "_i" from 1 to 1000 do {
        private _record = [format ["T_%1", _i], "Test", format ["Osoba%1", _i]] call kolmip_database_fnc_createPersonData;
        ["persons", _record] call kolmip_database_fnc_setRecordServer;
    };
    private _start = diag_tickTime;
    for "_i" from 1 to 20 do {
        ["persons", createHashMapFromArray [["search", "osoba99"]], 50, 0] call kolmip_database_fnc_queryServer;
    };
    private _query = (diag_tickTime - _start) * 50;
    _start = diag_tickTime;
    for "_i" from 1 to 1000 do { ["persons", "netId", "9:999"] call kolmip_database_fnc_findRecordIdServer };
    [_query, (diag_tickTime - _start)]
}] call T_onServer;
_times params [["_query", 999], ["_lookup", 999]];
["search in 1000 records takes less than 30 ms", _query < 30, format ["%1 ms", _query toFixed 2]] call T_check;
["indexed lookup takes less than 0.1 ms", _lookup < 0.1, format ["%1 ms", _lookup toFixed 4]] call T_check;

T_result = nil;
[{ ["persons", createHashMapFromArray [["search", "osoba"]], { T_result = _this }, [], 500] call kolmip_database_fnc_query }] call T_do;
["search limit is respected", [{ !isNil "T_result" }, 10] call T_wait && {count (T_result select 0 select 0) <= kolmip_database_maxSearchResults} && {T_result select 0 select 1}] call T_check;
[{ for "_i" from 1 to 1000 do { ["persons", format ["T_%1", _i]] call kolmip_database_fnc_deleteRecordServer } }] call T_onServer;
T_wantedPerson = _personId;
T_wantedUnit = _unit;
