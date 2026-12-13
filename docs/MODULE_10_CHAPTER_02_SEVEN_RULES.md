# Module 10 — Chapter 02: Seven Rules, One Exception

## Canon and scope

This module turns the approved Chapter 02 puzzle into a build-ready encounter specification. It does not add story events or alter canon. The chapter remains set in the secret basement beneath the abandoned bar, with the industrial district and OmniCorp archive as the wider locations. Preserve the central contradiction: Alex speaks to Kai, but Marcus cannot see Kai and waits for Alex's orders.

## Opening sequence

1. Alex wakes in the concrete basement. A metal table and a single lamp establish the room's visual center.
2. Kai explains the basement's ideology using the canonical line: “In this basement, there are no managers, no debts, and no names. Here we reclaim our humanity through real pain.”
3. The player can explore the noticeboard, locker, table, and torn ledger before or after the opening exchange.
4. Seven handwritten rule fragments are found across those surfaces. Six fragments share paper stock and pin-hole patterns; the seventh has a visibly different revision history.
5. Marcus can be spoken to after the opening exchange. He avoids reading the final line aloud. This is optional characterization, not a required gate.
6. The player may reconstruct the original order on the table/board. The original seventh rule and the rewritten doctrine remain distinguishable through physical evidence, not an explicit “correct” label.
7. The scene can be left without solving the puzzle. No chapter progression is blocked.

## Puzzle: Seven Rules, One Exception

### Evidence channels

| Source | Observable clue | Function |
|---|---|---|
| Noticeboard | Six fragments share paper stock, handwriting rhythm, and matching pin spacing | Establishes the common set and likely order |
| Torn edges | Irregular tears align between fragments | Allows physical reconstruction |
| Old ledger | A seventh rule is recorded in earlier wording | Establishes that the final doctrine changed |
| Locker sheet | Fresh graphite and pressure marks show a later rewrite | Establishes revision rather than a second original |
| Marcus | He pauses and avoids reading the final line aloud | Optional behavioral confirmation |

The core inference must be possible from at least two independent channels: physical reconstruction and the older ledger. Marcus is optional corroboration only.

### Interaction model

- Each fragment is a world object with a close-range interaction.
- Inspecting a fragment opens a focused document view with rotation controls, matching the established case-file visual language.
- The player selects a fragment and places it into one of seven board positions.
- A placement is reversible. Incorrect arrangements remain visible and can be changed.
- The game does not display “correct/incorrect”, glow the right slot, auto-snap a fragment, or reveal the sequence.
- Matching tear geometry and paper impressions are the player's feedback.
- The board records the current arrangement, but the final deduction is a separate optional action.
- A completed reconstruction adds an observation to the case file; it does not display a trust score or moral judgement.

### Internal solution (not player-facing)

The six original fragments belong to the same initial set. The seventh line was changed later to justify unquestioning obedience. The older ledger preserves the earlier wording. The altered version turns a conditional instruction into a doctrine that demands force if Alex later tries to stop the plan. This foreshadows the canonical Chapter 06 confrontation without exposing that future scene too early.

## Optional Marcus conversation

Marcus's loyalty is rooted in belonging and purpose, not stupidity or simple villainy.

- First conversation: he speaks proudly about the group and the sense of order the basement provides.
- If the player asks about the final rule, Marcus deflects and avoids reading it aloud.
- If the player has inspected both the old ledger and rewritten fragment, Alex can ask why the wording differs.
- Marcus admits only that “the wording changed after the meeting”; he does not explain who dictated it.
- If the player does not inspect the clues, Marcus's dialogue remains guarded and the optional insight is missed.
- No visible trust meter, consequence popup, or explicit puzzle hint is used.

## Data contract

Suggested chapter-scoped state, to be integrated only when the Chapter 02 runtime is implemented:

- `ch02_fragments_inspected`: unique fragment IDs inspected.
- `ch02_ledger_read`: boolean.
- `ch02_locker_inspected`: boolean.
- `ch02_board_slots`: seven slot IDs mapped to fragment IDs or null.
- `ch02_original_order_reconstructed`: boolean derived from the board arrangement.
- `ch02_rewrite_recognized`: boolean derived from the old-ledger comparison and rewritten fragment inspection.
- `ch02_marcus_doubt_heard`: boolean.
- `ch02_optional_insight_recorded`: boolean.

Do not bump or mutate Save Schema v1 until these fields are connected to a real Chapter 02 runtime. Then add a versioned migration that preserves every Chapter 01 field and validates chapter-scoped IDs.

## Art and UX direction

- Concrete basement, one practical overhead lamp, metal table, worn noticeboard, locker, torn ledger, damp service corridor.
- Keep the approved desaturated four-color palette and the same oblique isometric projection.
- Fragments must be legible at inspection scale; world sprites remain small and environmental.
- No objective banner, waypoint, floating labels, persistent glow, or tutorial arrows.
- The restrained proximity FX may bracket only the nearest available object when Alex is very close. It is not a puzzle hint and never identifies the correct fragment or board slot.

## Safety boundary

The story bible mentions a fictional attack on electrical infrastructure. Any future gameplay representation must remain abstract and fictional: no real-world instructions, component identification, wiring, access procedures, or operational sabotage steps. This module does not implement that sequence.

## Acceptance checks

- [ ] All seven fragments can be inspected and distinguished.
- [ ] The original order can be reconstructed from physical clues without Marcus.
- [ ] The older ledger and rewritten fragment establish a later revision.
- [ ] Every placement can be revised; no softlock is possible.
- [ ] Marcus's optional dialogue changes only when evidence prerequisites are met.
- [ ] No explicit hint, marker, glow, objective banner, or correctness label is shown.
- [ ] Chapter 01 save data remains readable after the future save migration.
- [ ] The chapter is tested in a real browser before it is described as playable.

## Content status

The exact wording of the seven rule sentences and the new dialogue lines is not supplied verbatim by the story canon. The prototype's wording is a provisional writing proposal stored in `data/chapter_02_seven_rules.json` and must be approved or revised before becoming immutable canon.

## Verification status

The design contract has a separate HTML5 Chapter 02 prototype slice documented in `docs/MODULE_11_CHAPTER_02_PROTOTYPE.md`. The slice is not a completed chapter, final-art build, Construct 3 project, or platform release.
