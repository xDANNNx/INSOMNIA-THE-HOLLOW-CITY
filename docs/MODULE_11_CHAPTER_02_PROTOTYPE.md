# Module 11 — Chapter 02 Prototype Implementation

## Deliverable

A separate HTML5 prototype slice is available at `prototype/chapter-02/index.html`. It is intentionally isolated from the Chapter 01 prototype and its save key. It is not a Construct 3 project and does not replace Chapter 01.

## Implemented systems

- One basement scene with the established 640×360 canvas, oblique projection, nearest-neighbor rendering, and approved four-color palette.
- Keyboard movement (WASD / arrows), E / Space interaction, touch joystick and interaction button, plus basic Gamepad left-stick / south-button input.
- The shared close-range interaction threshold is read from `data/chapter_02_seven_rules.json` (28 world units by default).
- The nearest available object receives the same restrained four-corner proximity FX used in Chapter 01. The FX is not a marker, objective, or puzzle hint.
- Seven physical paper fragments can be inspected. Inspected fragments become available in the board interface.
- Noticeboard, locker, and old ledger provide separate evidence channels. The locker/ledger expose the older wording of the seventh rule; the current fragment exposes the rewritten wording.
- Marcus has guarded dialogue before the player inspects both the ledger and locker. After both clues are read, his optional dialogue acknowledges that the wording changed after a meeting.
- The board accepts reversible fragment placement. Matching torn-edge glyphs are visible on the fragments and board positions; incorrect arrangements are retained and can be revised. There is no correctness popup or highlighted slot.
- A reconstructed sequence is recorded silently in the Case File. The case file contains only records the player has inspected.
- Save/load is isolated under `insomnia_hollow_city_ch02`, version 1, so it cannot overwrite the Chapter 01 save key.

## Puzzle content status

The seven rule sentences and the dialogue added to the JSON are **provisional writing proposals** because the supplied story canon defines the puzzle's evidence and narrative function but does not provide the exact wording of all seven rules. They are clearly marked in the data as `PROVISIONAL_TEXT_PENDING_CANON_APPROVAL`. Replace or approve these lines before treating them as immutable canon.

## Design constraints retained

- No waypoint, objective banner, floating world labels, explicit solution hint, or persistent object glow.
- Only the nearest available object inside the close interaction radius is indicated.
- Marcus is optional corroboration; the puzzle's primary evidence is environmental/documentary.
- The fictional infrastructure plot is not implemented here.

## Verification performed

- JavaScript syntax parsing.
- JSON parsing and structural checks for seven unique fragments and source/dialogue records.
- Static checks for the shared interaction threshold, proximity FX, fragment inspection, reversible board placement, optional Marcus branch, separate save key, and Case File.
- Source files were fetched again from the repository after commits.

## Not yet verified

No live browser playthrough, touch-device test, gamepad hardware test, save/load round-trip in a browser, accessibility audit, final pixel-art asset pass, or Construct 3 port has been performed. This slice is an implementation prototype, not a finished chapter.
