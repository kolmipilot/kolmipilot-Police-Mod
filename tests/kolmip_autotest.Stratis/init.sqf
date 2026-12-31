// Automated check of kolmipilot's Police Mod. Started by tests/run-tests.ps1, never part of the released mod.
call compile preprocessFileLineNumbers "common.sqf";
if (hasInterface) then { [] execVM "runner.sqf" };
