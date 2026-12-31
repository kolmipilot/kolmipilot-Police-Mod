#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Formats the mission date and time for records.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Date as YYYY-MM-DD HH:MM <STRING>
 *
 * Public: No
 */

date params ["_year", "_month", "_day", "_hour", "_minute"];
private _pad = { ["", "0"] select (_this < 10) };
format ["%1-%2%3-%4%5 %6%7:%8%9", _year, _month call _pad, _month, _day call _pad, _day, _hour call _pad, _hour, _minute call _pad, _minute]
