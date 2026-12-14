# Module 8 — Versioned Save & Restore

## Implemented in the Chapter 01 HTML5 prototype

The prototype now has explicit SAVE and LOAD controls and automatically checkpoints meaningful progress. The storage key is namespaced to this game and chapter: insomnia_hollow_city_ch01.

### Persisted state
- Current scene and player coordinates.
- Insomnia value, including a valid value of zero.
- Completed routine/interactions.
- Required and optional evidence collected.
- Deduction selected for The Clean Report.
- Independent forged/refused report decision.
- Current chapter label.

Dialogue currently in progress is intentionally not serialized. Manual saving is disabled during an active dialogue and during the fire transition so a restore cannot strand the player in an intermediate scene. Loading returns to the last stable interaction checkpoint rather than restoring a half-typed line or open choice panel.

### Checkpoint policy
Autosave occurs after:
- Completing a morning routine interaction.
- Entering OmniCorp or the clinic.
- Inspecting evidence.
- Selecting a deduction.
- Making the forged/refused report decision.
- Completing the fire sequence and reaching the basement.
- Completing the basement training interaction.

Manual SAVE and LOAD remain available in the prototype HUD.

## Data contract

The version 1 JSON schema is data/save_schema_v1.json.

- version is mandatory and must equal 1.
- scene is restricted to known Chapter 01 scenes.
- Player coordinates and Insomnia are clamped during restore.
- Choice and deduction values use allow-listed enums.
- Evidence and completed IDs are arrays; they are restored as runtime Sets.
- Unknown or malformed save data is rejected rather than partially trusted.

## Storage and portability

The HTML5 prototype uses browser localStorage. This is suitable for the browser prototype, but it is not the final cross-platform storage contract.

For the Construct 3 implementation:
- Keep the same logical save fields and version.
- Use Construct 3's supported local storage/save mechanisms for each export target.
- Do not assume a browser origin, Windows package, Android package, and iOS package share the same physical save location.
- If cloud synchronization is added later, treat it as a separate optional service; local saves must remain usable offline.

## Migration policy

Never silently reinterpret a save from a newer version.
- Same version: validate and restore.
- Older supported version: run an explicit migration function, then validate the migrated object.
- Newer or unsupported version: preserve the stored bytes and show an incompatibility message; do not overwrite it automatically.

The current prototype supports version 1 only. No migration from earlier public save formats is needed yet.

## Verification performed

- JavaScript syntax parsed successfully after save/load integration.
- Static checks confirm the save/load controls, version check, state serialization, restore allow-lists, and autosave hooks are present.
- A zero-Insomnia restore bug was corrected so a legitimate value of 0 is not replaced by the default.
- No real browser storage round-trip, multi-device transfer, Windows package persistence, or Construct 3 save test has been run.

## Next steps

1. Add automated round-trip tests in a browser harness.
2. Add a version 2 migration test before expanding the save schema.
3. Port the state contract into Construct 3 global variables and a single save/load Event Sheet.
4. Test save persistence separately on Windows, Web, Android, and iOS.
