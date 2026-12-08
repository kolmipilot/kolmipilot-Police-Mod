# Database API

## Overview

The `kolmip_database` addon stores mission-scoped records in `missionNamespace` on the server (`GVAR(tables)`). Clients communicate asynchronously through CBA events rather than holding full database copies.

## Tables & Record Schemas

### `persons` Table

<!-- TODO: Document standard fields (`id`, `firstName`, `lastName`, `fullName`, `isPlayer`, `uid`, `face`, `speaker`, `isPolice`, `isWanted`, `wantedReason`, `drivingLicense`, `gunLicense`, `criminalRecord`, `vehicles`, `notes`, `netId`, etc.). -->

### `vehicles` Table

<!-- TODO: Document standard fields (vehicle ID, plate, owner link, class/type, registration/wanted status, notes). -->

## Client & Server Functions

<!-- TODO: Document public API functions (`query`, `getRecord`, `saveRecord`, `deleteRecord`, `registerUnit`, `getPerson`, `getPersonByUnit`, `searchPersons`, `savePerson`, `deletePerson`, `addCrime`, `setWantedStatus`, etc.) and CBA events (`queryServer`, `getRecordServer`, `saveRecordServer`, `deleteRecordServer`, `recordChanged`). -->
