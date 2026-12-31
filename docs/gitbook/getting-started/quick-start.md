# Quick Start Guide

This guide walks through setting up a basic playable police patrol scenario in the Eden Editor.

## 1. Place a Police Officer

1. Place a playable unit.
2. Open its attributes and enable **Police Status** under **Police Mod**. You can also synchronize the unit with the **Configure Person Status** module.
3. Add the police tablet (`kolmip_tablet_policeTablet`) and spike strips (`kolmip_spikes_spikeStrip`) to its inventory.

## 2. Configure Civilians & Vehicles

You do not have to configure civilians. An ID or vehicle check creates the record when it is needed.

To prepare a specific person, set **Person Status**, **Warrant Reason** and **Danger Level** in the unit attributes. To prepare a vehicle, use the **Register Vehicle** module.

To get interventions during the mission, place at least one **Mission Spawn Point** module. See [Dynamic Interventions](../mission-makers/dynamic-interventions.md).

## 3. Optional: Set Up Dispatch & EMS

Enable **Dispatcher Status** or **EMS Status** on playable units. A unit can have several roles. Without a dispatcher, new interventions go to the nearest free patrol by default.

## 4. Test In-Game

1. Open the tablet with `Ctrl + T` and search for a person.
2. Walk up to a civilian and choose **Talk** in the ACE menu.
3. Ask for an ID, then check the data over the radio or on the tablet. Choose **Talk** again to continue.
4. Stop a vehicle with `Shift + Ctrl + S` and check its plate.
5. Deploy a spike strip with `Ctrl + K` and drive over it.
