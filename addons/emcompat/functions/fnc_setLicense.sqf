#include "\x\cba\addons\main\script_macros_common.hpp"

private _car = param [0, objNull, [objNull]];
private _carType = typeOf _car;
private _carName = str _car;
private _skipRandomization = (
    ((getArray (missionConfigFile >> "disableRandomization")) findIf {
        (_carType isEqualTo _x) || (_carType isKindOf _x) || (_carName isEqualTo _x)
    }) != -1
) || (_car getVariable ["BIS_enableRandomization", true]);

if !(local _car) exitWith {false};
if !(_skipRandomization) exitWith {false};

private _license = param [1, "", [""]];
_license = toLower(_license);

private _licenseAlphaArray 		= ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","-"];
private _licenseNumericArray 	= ["0","1","2","3","4","5","6","7","8","9"];
private _licenseSelections	 	= [20,21,22,23,24,25,26];

if (_license == "") then
{
	{
		private _licenseRandom = _licenseAlphaArray;
		if (_x > 6) then { _licenseRandom = _licenseNumericArray; };

		_licenseRandom = selectRandom _licenseRandom;
		_car setObjectTextureGlobal [_x, format["d3s_cars_core\license\%1.paa", _licenseRandom]];

		_license = _license + _licenseRandom;
	} forEach _licenseSelections;
} else {
	private _licenseArr = _license splitString "";
	_licenseArr resize 7;
	{
		private _licenseChar = _licenseArr select _forEachIndex;
		if(isNil{_licenseChar}) then { _licenseChar = ""; };

		if (_licenseChar in _licenseAlphaArray OR _licenseChar in _licenseNumericArray) then
		{
			_car setObjectTextureGlobal [_x, format["d3s_cars_core\license\%1.paa", _licenseChar]];
		} else {
			_car setObjectTextureGlobal [_x, ""];
		};
	} forEach _licenseSelections;
};

private _finalPlate = toUpper _license;

// Logowanie TRACE_1 (zapisze się do RPT jeśli masz zdefiniowany DEBUG_MODE_FULL lub używasz standardowego makra CBA)
TRACE_1("Ustawianie tablicy rejestracyjnej dla pojazdu",_car);

// Ustawienie natywnej tablicy w następnej klatce przez CBA
_car setVariable [QEGVAR(database,plate), _finalPlate, true];
[{
	params ["_veh", "_plate"];
	if (!isNull _veh && {local _veh}) then {
		_veh setPlateNumber _plate;
	};
}, [_car, _finalPlate]] call CBA_fnc_execNextFrame;

true;
