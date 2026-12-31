# Automated tests

`run-tests.bat` starts Arma 3 in a window, checks the functions of the mod on Stratis and writes `results/<date>/report.html` with the results and screenshots.

| Command | What it does |
| --- | --- |
| `run-tests.bat` | Single player. The game loads the test mission directly. |
| `run-tests.bat -Mode mp` | Local dedicated server and one client on the same computer. |
| `run-tests.bat -Mode all` | Both runs, one after another. |
| `run-tests.bat -Sections "tablet,dialogue"` | Only the chosen sections. `environment` and `database` always run. |

## Requirements

- Windows, Arma 3, CBA_A3 and ACE3 from the Workshop, Steam running
- The mod to test in `tests/@kolmip-test`, or its folder in the `-Mod` parameter
- Nothing else in front of the game window. Do not use the computer during the run, because the screenshots show the game window as it looks on the screen.

Folders that are not found automatically can be given with `-Arma3`, `-Cba` and `-Ace`.

## What changes on the computer

- The game uses a temporary profile, so the settings and keys of the player are not touched.
- BattlEye is not used.
- In `mp` mode the mission is copied to `MPMissions` in the game folder and removed after the run. The server accepts only local connections.
- Only the game processes started by the script are closed.
- Results stay in `tests/results`.

## Sections

`kolmip_autotest.Stratis/sections` has one file per area: environment, database, tablet, dialogue, spikes, towing, dispatch, missions, custom, spawners, equipment and respawn (`mp` only). A failed section does not stop the others.

## Not covered

- Two real clients at the same time, for example two officers in one dialogue
- Module dialogs in Eden and Zeus
- Long sessions and servers with other mods
