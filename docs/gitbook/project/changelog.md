# Changelog

## Unreleased

### Added

- Dialogue window with hidden personality, stress, searches, refusals and escapes (`kolmip_dialogue`).
- Interventions: reckless driving, drug dealing, disturbance, theft and gang shooting.
- Mission Director and Custom Mission modules, automatic assignment of patrols.
- Towing of vehicles with a reason, a database entry and a police car park (`kolmip_towing`).
- Public trust, warnings, tickets, apologies and witness questions in the dialogue window.
- `kolmip_spikes_tyreResistChance`: a tire can resist the spike strip.
- Automated tests with a report and screenshots (`tests`).
- Sentence field when a person is sent to prison.
- Dispatch and EMS, civilian spawner, vehicle spawner and radio checks.

### Changed

- A deployed spike strip has its handle on the side of the officer.
- Dispatch requests are split into smaller functions. The strict HEMTT check in GitHub Actions passes.
- The dialogue window no longer shows the police record. The person shows an ID, and the officer checks it over the radio or on the tablet and comes back to the same conversation.
- The equipment wheel has segments only for carried weapons.
- New look of the radial equipment menu: round wheel, icons for each kind of weapon and a preview in the middle.
- New model of the spike strip.
- The database uses indexes, sends only changed fields and answers in pages.
- Client requests go through one checked entry point on the server.
- Dispatch sends only changed incidents.
- `kolmip_spikes_punctureAllWheels` now works and is disabled by default.
- `saveRecord`, `savePerson`, `deleteRecord` and `deletePerson` were replaced with `patchRecord`.

### Fixed

- Rear wheels were not punctured by the spike strip.
- Interventions with a wanted vehicle often did not appear, because the generated plate was invalid.
- The vehicle list of the tablet did not load after switching the tab, and the wanted list could skip a person.
- Reckless driving sometimes did not appear near the coast.
- The conversation window did not scroll to the newest line.
- The dispatch panel did not fit in the tablet window.
- Database answers did not reach remote players on a dedicated server.
- The generator stopped after it reached the limit of active interventions.
- The search limit was ignored.
- Police, dispatcher and EMS roles were lost after respawn.
- Generated incident texts used the language of the server.

## v0.4.0

<!-- TODO: Add release notes for v0.4.0. -->

## v0.3.0

<!-- TODO: Add release notes for v0.3.0. -->
