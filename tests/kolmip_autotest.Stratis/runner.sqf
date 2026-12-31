waitUntil { uiSleep 0.2; !isNull player && {player isEqualTo player} && {time > 1} && {!isNull findDisplay 46} };
if (isMultiplayer) then { waitUntil { uiSleep 0.2; getClientStateNumber >= 10 } };
// The loading screen of the map fades out first.
uiSleep 8;
["START", ["singleplayer", "dedicated server"] select (isMultiplayer && !isServer), productVersion select 2, productVersion select 3] call T_log;

player allowDamage false;
player setCaptive true;

// Flat open ground: the runway of the island.
private _origin = getArray (configFile >> "CfgWorlds" >> worldName >> "ilsPosition") + [0];
private _direction = getArray (configFile >> "CfgWorlds" >> worldName >> "ilsDirection");
private _heading = (_direction select 0) atan2 (_direction select 2);
T_base = [];
{
    private _position = _origin getPos [_x, _heading];
    if (T_base isEqualTo [] && {!surfaceIsWater _position} && {(_position isFlatEmpty [-1, -1, 0.05, 25, 0]) isNotEqualTo []}) then { T_base = _position };
} forEach [-300, 300, -200, 200, -450, 450, -600, 600];
if (T_base isEqualTo []) then { T_base = getPosATL player };
T_base set [2, 0];
T_heading = _heading;
player setPosATL T_base;
player setDir T_heading;
uiSleep 3;

// The script on the computer can limit the run to chosen sections. The first two prepare the others.
private _only = if (fileExists "only.sqf") then { call compile preprocessFileLineNumbers "only.sqf" } else { [] };
{
    if (_only isEqualTo [] || {(_x select 1) in (["environment", "database"] + _only)}) then { _x call T_run };
} forEach [
    ["Srodowisko", "environment", 60],
    ["Baza danych", "database", 90],
    ["Tablet", "tablet", 150],
    ["Dialogi", "dialogue", 240],
    ["Kolczatka", "spikes", 180],
    ["Odholowanie", "towing", 120],
    ["Dyspozytornia", "dispatch", 90],
    ["Interwencje", "missions", 420],
    ["Misja wlasna", "custom", 90],
    ["Spawnery", "spawners", 120],
    ["Wyposazenie i wiezienie", "equipment", 90],
    ["Odrodzenie", "respawn", 60]
];

["DONE", T_passed, T_failed] call T_log;
uiSleep 3;
endMission (["LOSER", "END1"] select (T_failed == 0));
