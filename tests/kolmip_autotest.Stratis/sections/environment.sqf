{
    [format ["addon %1", _x], isClass (configFile >> "CfgPatches" >> _x)] call T_check;
} forEach [
    "cba_main", "ace_main", "kolmip_main", "kolmip_common", "kolmip_database", "kolmip_tablet", "kolmip_interactions", "kolmip_dialogue",
    "kolmip_missions", "kolmip_spikes", "kolmip_towing", "kolmip_equipment", "kolmip_props", "kolmip_vehiclespawner", "kolmip_civilianspawner"
];

["player becomes a police officer", [{
    params ["_player"];
    [_player, 3] call kolmip_database_fnc_registerConfiguredPerson
}, [player]] call T_onServer] call T_check;
["client knows the police role", [{ [player] call kolmip_common_fnc_isPolice }, 5] call T_wait] call T_check;
["officer has a database record", (player getVariable ["kolmip_database_personId", ""]) isNotEqualTo ""] call T_check;

player addBackpack "B_AssaultPack_blk";
player addItem "kolmip_tablet_policeTablet";
["tablet item can be carried", "kolmip_tablet_policeTablet" in items player] call T_check;
["model of the spike strip exists", fileExists "\z\kolmip\addons\spikes\data\kolczatki.p3d"] call T_check;
player setDir T_heading;
["start"] call T_shot;
