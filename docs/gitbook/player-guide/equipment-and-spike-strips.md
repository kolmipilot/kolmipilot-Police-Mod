# Equipment & Spike Strips

## Radial Equipment Menu

The radial menu (`kolmip_equipment`) lets players quickly switch between carried primary and secondary weapons without opening the inventory.

- **Default Keybind:** `Shift + Ctrl + E` (`kolmip_equipment_openRadialMenu`)
- **Use:** Point at a segment to see the weapon in the middle of the wheel and click to take it out. The weapon in your hands has a blue icon.
- **Capacity:** The wheel has one segment for each weapon in your slots, uniform, vest and backpack, up to 8. When you carry more than 8 weapons, the last segment shows how many are missing.
- **Supported Equipment:** Carried primary and secondary weapons (e.g., sidearm, taser, baton) while preserving weapon state/attachments.

<!-- TODO: Add screenshots of the radial menu UI. -->

## Spike Strips

- **Inventory Item:** `kolmip_spikes_spikeStrip`
- **Deployed Object:** `kolmip_spikes_spikeStripDeployed`

### Deploying & Retrieving

Deploy a strip with ACE Self-Interaction under **Equipment**, with the scroll menu or with `Ctrl + K`. Retrieve it with the ACE menu or the scroll menu of the strip.

### Wheel Puncturing Behavior

Each wheel is checked when it crosses the strip, so a car that only clips the strip loses only the tires on that side. With `kolmip_spikes_punctureAllWheels`, all wheels are hit at once.

Each tire has a 10% chance to resist (`kolmip_spikes_tyreResistChance`). Half of the resisting tires are damaged but keep the air, the other half stay intact.

When `kolmip_spikes_reusableAfterHit` is enabled, the strip stays active. Otherwise it is spent after the first vehicle and disappears.
