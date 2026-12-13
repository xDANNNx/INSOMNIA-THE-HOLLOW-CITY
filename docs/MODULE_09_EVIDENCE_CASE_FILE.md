# Module 09 — Evidence Case File & Inspection

## Scope

This module documents the first playable investigation inventory layer in the Chapter 01 HTML5 prototype. It is an evidence case file, not a generic loot bag: the records Alex physically examines become available for later inspection.

## Implemented behavior

- A CASE FILE control opens a dedicated overlay; I opens it on a keyboard.
- The list contains only records already examined in the world.
- Selecting a record displays its title, a compact document facsimile, and a transcription of its observable details.
- ROTATE − / ROTATE + rotates the paper facsimile in 15-degree increments for tactile inspection.
- Closing the overlay returns to the same scene and player position.
- Movement and interaction are paused while the case file is open.
- Keyboard, mouse, touch and gamepad gameplay interactions are prevented from leaking through the overlay.
- Evidence remains part of the existing save contract because the collected evidence IDs are already serialized in Save Schema v1.

## Chapter 01 evidence catalog

| ID | Record | Observable information |
|---|---|---|
| labSlip | Lab sample slip 04-B | Collection time, intact seal, contamination reading |
| shiftLog | Night shift log | Pump failure time and amended-entry note |
| incidentReport | Official incident report | Official sample time and supervisor signature |
| printerDraft | Discarded printer draft | Same report number and earlier timestamp |

The case file stores observations, not puzzle answers. It does not label evidence as true/false, highlight contradictions, reveal the deduction, or mark the next objective.

## UX and accessibility constraints

- No item glow, waypoint, floating world labels, or solution hints.
- The inventory is optional and may be opened at any time after collecting at least one record.
- A collected record can be revisited without replaying its original dialogue.
- The overlay uses responsive layout for narrow touch screens.
- The prototype's paper rotation is a visual inspection affordance, not a claim of a fully modelled 3D object.

## Persistence

No new save field is required for this module. The existing evidence ID array is the source of truth and rebuilds the case file after loading. Selection and paper rotation are temporary UI state and are intentionally not saved.

## Verification performed

- JavaScript syntax parsed successfully after the case-file integration.
- Static checks confirm all four evidence records have catalog entries, evidence list rendering, record selection, rotation controls, and an overlay input pause.
- Static checks confirm the feature reuses the version 1 evidence array rather than duplicating inventory state.
- No actual browser interaction test, touch-device test, screen-reader audit, or Construct 3 port has been performed.

## Next steps

1. Add physical object inspection and contextual item use only when the story bible supplies canonical objects and interactions.
2. Add a journal view for player-authored observations, separate from evidence transcriptions.
3. Port the case-file UI and evidence IDs into Construct 3 Event Sheets.
4. Test the case file on iPhone Safari and Windows desktop browsers.
