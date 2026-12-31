player setPosATL T_base;
player addMagazine "16Rnd_9x21_Mag";
player addWeapon "hgun_P07_F";
player addWeapon "arifle_MX_F";
{ backpackContainer player addWeaponCargoGlobal [_x, 1] } forEach ["hgun_Pistol_heavy_02_F", "SMG_01_F", "srifle_EBR_F", "LMG_Mk200_F"];
player selectWeapon "hgun_P07_F";
uiSleep 1;
[{ [] call kolmip_equipment_fnc_openRadialMenu }] call T_do;
["wheel has one segment for each weapon", [{
    private _count = count ([player] call kolmip_equipment_fnc_getRadialWeapons);
    _count > 0 && {(findDisplay 78500 getVariable ["kolmip_equipment_segmentCount", 0]) == _count}
}, 3] call T_wait] call T_check;
["radial menu opens", [{ !isNull findDisplay 78500 }, 3] call T_wait] call T_check;
["radial menu shows every weapon", count (uiNamespace getVariable ["kolmip_equipment_displayWeapons", []]) == 6, str (uiNamespace getVariable ["kolmip_equipment_displayWeapons", []])] call T_check;
setMousePosition [safeZoneX + safeZoneW / 2, safeZoneY + safeZoneH / 2];
["menu_kolowe"] call T_shot;

// Points at the segment of the revolver and takes the weapon out.
private _index = (uiNamespace getVariable ["kolmip_equipment_displayWeapons", []]) find "hgun_Pistol_heavy_02_F";
private _angle = _index * 60;
setMousePosition [
    safeZoneX + safeZoneW / 2 + 0.37 * sin _angle * 0.66 * safeZoneH * 0.75,
    safeZoneY + safeZoneH / 2 - 0.37 * cos _angle * 0.66 * safeZoneH
];
uiSleep 0.5;
[{ [findDisplay 78500] call kolmip_equipment_fnc_updateRadialSelection }] call T_do;
["segment under the mouse is selected", (findDisplay 78500 getVariable ["kolmip_equipment_selectedSegment", -1]) == _index] call T_check;
["menu_kolowe_wskazanie"] call T_shot;
[{ [findDisplay 78500, 0] call kolmip_equipment_fnc_onRadialMenuClick }] call T_do;
["clicked weapon is taken out", [{ handgunWeapon player isEqualTo "hgun_Pistol_heavy_02_F" && {isNull findDisplay 78500} }, 5] call T_wait, handgunWeapon player] call T_check;
closeDialog 0;
uiSleep 0.5;
["police bat has the baton icon", "icon_baton" in (["Police_Bat"] call kolmip_equipment_fnc_getRadialIcon)] call T_check;
["combat weapon has no baton icon", !("icon_baton" in (["arifle_MX_F"] call kolmip_equipment_fnc_getRadialIcon))] call T_check;

[{ [player, "id", name player, "TEST", true] call kolmip_interactions_fnc_displayPlayerDocument }] call T_do;
["dokument_gracza"] call T_shot;

// Prison
private _unit = [T_base getPos [5, T_heading], []] call T_civilian;
private _prison = T_base getPos [80, T_heading + 180];
private _personId = [{
    params ["_unit", "_prison"];
    [_unit, 2, "Test"] call kolmip_database_fnc_registerConfiguredPerson;
    missionNamespace setVariable ["kolmip_tablet_prisonAreas", [createHashMapFromArray [["position", _prison], ["width", 3], ["depth", 3], ["height", 2]]]];
    _unit getVariable ["kolmip_database_personId", ""]
}, [_unit, _prison]] call T_onServer;
[{ ["kolmip_tablet_prisonRequest", [player, _this select 0, "2 lata"]] call kolmip_common_fnc_sendServerRequest }, [_personId]] call T_do;
["prison transfer updates the record", [{
    params ["_personId"];
    [{
        private _record = ["persons", _this select 0] call kolmip_database_fnc_getRecordServer;
        count _record == 0 || {_record getOrDefault ["isImprisoned", false]}
    }, [_personId]] call T_onServer
}, 20, [_personId]] call T_wait] call T_check;
