# Module 7 — Chapter 01 Puzzle & Consequence Implementation

## Scope

This module records the implemented HTML5 prototype behavior for the first OmniCorp investigation. It is a prototype implementation reference, not a Construct 3 project or a claim that the chapter is production complete.

## The Clean Report — playable interaction flow

### Required evidence
- **Lab sample slip:** sample 04-B was logged at 06:40 and records contamination above the permitted threshold.
- **Shift log:** a pump failure was recorded at 02:10; the entry was amended after the morning supervisor arrived.
- **Incident report:** the official version lists the sample at 08:40 and carries a signature from a supervisor who was not on site.

The player inspects each paper individually. After all three required records have been examined, a deduction choice becomes available:
- The timeline was altered.
- The readings are probably a clerical mistake.
- There is not enough to conclude.

The correct interpretation is not announced. The selected theory is stored as internal state and changes Henderson's response.

### Optional corroborating clue
A discarded printer draft contains the same report number with a 06:40 timestamp. It is not required to reach the deduction choice. Finding it strengthens Alex's later evidence-led conversation with Maya.

### Independent corporate decision
After speaking with Henderson, the player separately chooses whether Alex forges the report or refuses. This choice must not be conflated with the deduction:
- deductionMade records the player's interpretation of the evidence.
- choiceMade records Alex's decision under workplace pressure.
- evidence records which documents have been inspected.

### Delayed callback
Maya's Chapter 01 conversation checks choiceMade, deductionMade, and whether the printer draft was found. Her response changes to reflect what Alex did and what he can substantiate. The scene remains part of the canonical chapter sequence.

## Prototype state contract

| State | Type | Purpose |
|---|---|---|
| evidence | Set of IDs | Records examined evidence |
| activeEvidence | String | Current document dialogue being inspected |
| deductionMade | String | Player's interpretation |
| choiceMade | String | Forged/refused report decision |
| activeNpc | String | NPC dialogue continuation state |
| completed | Set of IDs | One-time interactions and scene beats |

These are prototype runtime variables. They are not yet a versioned save schema.

## UX and narrative constraints

- No floating labels, quest banners, waypoint markers, glow, or solution indicators.
- Environmental placement and proximity are the interaction language.
- Do not show relationship points or a correctness badge.
- The optional printer draft adds corroboration; it must not become a mandatory gate.
- The player may leave without the optional clue.
- Evidence inspection is repeatable; the deduction is triggered only after the three required records are known.
- Henderson's forged/refused decision remains a separate canonical story beat.

## Input behavior

- Keyboard: WASD/arrows move; E/Space interact or advance.
- Mouse: click in the scene to perform the same context-sensitive interaction.
- Touch: virtual joystick and on-screen interaction button.
- Gamepad: left stick/D-pad move; south face button interacts/advances.

This is prototype-level input support. The final Construct 3 Input Manager must normalize these sources into shared gameplay actions and add remapping/settings.

## Verification performed

- JavaScript syntax parsed successfully using the JavaScript Function constructor.
- Verified the prototype source contains all three required evidence interactions, the deduction branch, the optional printer-draft interaction, the separate report choice, and Maya's state-aware callback.
- No actual blind playtest, iPhone device test, Windows desktop test, performance test, or Construct 3 import/build has been performed yet.

## Next implementation tasks

1. Replace the prototype's temporary scene geometry with consistent production pixel-art assets.
2. Implement the same evidence and choice state in Construct 3 Event Sheets.
3. Persist the choice/evidence state in a versioned save record.
4. Add a later chapter callback to the forged/refused and evidence branches.
5. Playtest the clue chain without revealing the solution to the tester.
