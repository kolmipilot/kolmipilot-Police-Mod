# Interactions & Traffic Stops

## Stopping Pedestrians & Vehicles

Look at a person or an occupied vehicle and press `Shift + Ctrl + S`, or use the scroll menu. The limit is 20 m on foot and 100 m from a vehicle by default. Most people stop. Dangerous people may run or attack.

## Person Checks (ACE Interactions)

- **Check ID** — Ask the person for the ID first, then use the radio check. The answer shows the name and the wanted status.
- **Check Driving License** — Ask the person for the license first, then use the radio check. The answer shows whether the license is valid.
- **Ask Purpose** — The person says where they are going. An unclear answer is a hint, not a proof.
- **Arrest / Surrender** — The person surrenders, runs or attacks. The danger level decides which one is more likely. A person in a vehicle gets out before surrendering.
- **Release** — The person or vehicle can continue on its way.

## Conversations

Choose **Talk** in the ACE menu of a person, or of a vehicle to pick somebody inside. The person has to be within 10 m. The window shows the conversation and what you can say now.

- Explaining the reason and calming the person lowers stress. Orders and searches raise it.
- The name is unknown until the person shows an ID. The window shows only the data from the ID. Choose **Check the data from the ID** for a radio check or the tablet.
- Press `Esc` to leave. Choose **Talk** again and the conversation continues where it stopped.
- A person can refuse an ID or a search. You can insist, but a guilty person may run or attack.
- Interventions add their own questions, for example about an argument or a bag.
- After an ID you can give a warning or a ticket. A ticket is saved as a minor charge.
- After a search that finds nothing you can apologize.
- You can ask people about something suspicious nearby. If they trust the police, they point to an active intervention within 2 km.
- You can arrest the person or let them go from the window.

The person remembers what was said when you talk again. Only one officer can talk to a person at a time.

### Public Trust

The window shows how much people trust the police, from 0 to 100. The value is shared by all officers and starts at 50.

- It rises when officers explain the reason, calm people down, apologize and let innocent people go.
- It falls after a killed bystander, the arrest of an innocent person, empty searches and pressure.
- High trust makes people cooperate and share information. Low trust makes them refuse more often.
- Aiming a weapon at a person raises stress.

`kolmip_dialogue_enableTrust` turns this off.

## Towing Vehicles

Use **Have the vehicle towed** in the ACE menu of an empty vehicle or a wreck and choose the reason. The vehicle is locked until the tow truck arrives, 30 seconds by default. Towing is cancelled if somebody is inside.

The database saves the reason, the officer and the date, and the **Vehicles** tab of the tablet shows them. If the owner is a player, they get a message with the reason.

The vehicle is moved to the police car park of the mission. Use **Release from the car park** on the vehicle to give it back. Without a free place in a car park, and for wrecks, the vehicle is removed.

## Vehicle Plate Checks

Use the ACE action on a vehicle to read the plate, or the self-interaction for vehicles nearby. Enter the plate in the **Vehicles** tab of the tablet to see the owner and the wanted status.

## Civilian & Suspect Behavior

Each person has a hidden profile that only the server knows: a danger level from 0 to 10, stress, willingness to cooperate and one of three categories.

- **Clean:** no record and no crime.
- **Wanted:** the database shows a warrant. The person may not know about it.
- **Unregistered:** the person committed a crime, but the database shows nothing. Watch the behaviour and search the person.

When encounter registration is enabled, a check creates a record for a person who has none.
