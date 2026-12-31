# Police Tablet

## Obtaining & Opening the Tablet

- **Inventory Item:** `kolmip_tablet_policeTablet`
- **Access Methods:** ACE Self-Interaction, scroll-menu action, or `Ctrl + T` (`kolmip_tablet_openKey`).

> [!IMPORTANT]
> When `kolmip_database_requirePoliceAuth` is enabled, possessing the tablet item alone does not grant access — the unit must be authorized (`Police`, `Dispatcher`, or `EMS`).

## Tablet Sections

### Person Search & Records

Search by name, record ID or player UID. The list loads more results on demand. A record shows licenses, notes, registered vehicles and offenses. Notes that you are typing stay in place when another officer changes the record.

### Wanted Persons & Criminal History

The filter shows wanted people only. In a record you can issue or clear a warrant with a reason, add a charge with a level from 1 to 5, and send a person to prison with a sentence.

### Vehicle Search & Registration

Search by plate, vehicle name or owner. The record shows the class, type, owner, wanted status and notes.

### Dispatch Tab

Incidents, assignments and EMS requests. See [Dispatch & EMS](dispatch-and-ems.md).
