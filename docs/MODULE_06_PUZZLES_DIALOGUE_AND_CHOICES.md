# Module 6 — Psychological Dialogue, Consequential Choices & Signature Puzzles

## Design objective
Make the player feel like an investigator inside a deteriorating mind. Every puzzle, prop, conversation, and branch must serve at least one narrative function: reveal character, expose a contradiction, change access, foreshadow a later event, or recontextualize an earlier scene. No filler puzzles and no decorative mechanics without a purpose.

## Puzzle philosophy
The reference is the *method* of classic survival-horror puzzles: environmental observation, layered clues, physical manipulation, document comparison, audio patterns, and spatial reasoning. Puzzle content must remain original to INSOMNIA and grounded in its city, corporate cover-up, Project Ash, and Alex's unreliable perception.

### Rules
- No direct hints, objective text, glowing solutions, waypoint markers, or automatic solution popups.
- Every mandatory puzzle has at least two independent clue channels (for example document + sound, or visual wear + NPC behavior).
- Optional puzzles can be missed without breaking the main story.
- Critical puzzle logic is deterministic and fair; no random guessing or pixel-perfect interaction.
- Wrong attempts create diegetic consequences: lost time, noise, suspicion, a changed NPC attitude, or a recoverable detour.
- Never softlock the player. Every mandatory puzzle has a fallback route or a way to revisit evidence.
- The journal stores observations, not conclusions. It must not solve the puzzle for the player.
- Accessibility changes presentation/input difficulty, never reveals the answer.

## Eight signature puzzles
The machine-readable definitions, clue channels, reasoning, outcomes, failure rules, and internal solutions are in `data/puzzles_and_dialogue_design.json`.

1. **CH01 — The Clean Report:** compare the laboratory slip, shift log, and altered incident report. The player understands why Henderson's request matters before choosing to comply or refuse.
2. **CH02 — Seven Rules, One Exception:** reconstruct torn rule fragments and notice that the final doctrine was rewritten. Optional insight into Marcus's doubts.
3. **CH03 — The Empty Platform:** combine damaged announcements, old signage, fresh ash, and tunnel acoustics to navigate a memory-fractured metro.
4. **CH04 — The Patient Who Wasn't There:** compare appointment cards, cassette indexing, and a pharmacy receipt. The evidence foreshadows Cross's reveal without prematurely confirming it.
5. **CH05 — Three Silent Stations:** an abstract fictional signal-routing puzzle built from maintenance diagrams and audio/visual status feedback. It is not a real-world device or explosive procedure.
6. **CH06 — The Room That Remembers:** read crowd behavior, a roster, and room layout to infer a less watched route through the hostile basement.
7. **CH07 — Forty Floors of Paper:** reconstruct a corporate emergency timeline from service logs, evacuation notices, and physical wear.
8. **CH08 — The Mirror Has No Second Shadow:** connect earlier evidence to camera and audio feeds. The final act is recognition, not a keypad code.

## Dialogue system: subtext and memory
Conversations should feel authored, not like quest menus. Use:
- **Subtext:** characters avoid the truth for understandable reasons.
- **Silence:** allow the player to withhold an answer; silence can change the room.
- **Deflection:** Alex can answer a different question, lie, admit uncertainty, or confront someone with a specific clue.
- **Evidence-led confrontation:** only show a challenge option when the player actually found the relevant evidence.
- **Memory callbacks:** NPCs refer to specific past choices, promises, lies, and discovered records.
- **Unreliable perception:** a line may be heard differently at high Insomnia, but the objective evidence must remain recoverable.
- **No morality labels:** never label a choice “good”, “bad”, “correct”, or show trust/influence point changes.
- **Delayed consequences:** a choice may alter later access, an NPC's willingness to speak, the detail they disclose, or who arrives in a scene.

### Choice design template
Each meaningful choice must define:
1. Immediate emotional intent (what Alex is trying to protect or avoid).
2. What the NPC believes happened.
3. Immediate reaction (gesture, pause, interruption, change of subject).
4. Persistent state mutation (relationship/access/suspicion/evidence integrity).
5. At least one later callback.
6. Whether the branch rejoins the canonical story or creates a meaningful alternate route.

Avoid binary “yes/no” choices unless the dilemma itself is the point. Prefer choices that reveal *how* Alex responds: confess, deflect, stay silent, present evidence, or manipulate.

## Dialogue atmosphere
- Use variable pauses, interrupted lines, overlapping room tone, and character-specific speech rhythms.
- Keep Kai's lines intimate and persuasive early; later they become possessive and repetitive.
- Maya asks precise questions and notices inconsistencies; she should not act as a tutorial narrator.
- Vance uses evidence and controlled pressure rather than generic threats.
- Cross speaks clinically but allows emotional history to surface.
- Marcus's loyalty should be believable: he needs belonging and purpose, not simply obedience.
- Let important dialogue breathe. Do not fill every silence with text.

## Gameplay texture with purpose
- Environmental objects should either reveal history, alter traversal, create a tactical option, or reinforce a motif.
- Combat arenas need meaningful cover, escape routes, breakable light sources, and readable enemy behavior.
- Stealth spaces need patrol logic, sound surfaces, sightlines, and hiding places that tell a story.
- Repeated motifs (mirrors, ash, clocks, missing records, the number 40) must evolve in meaning.
- Every collectible clue should have a provenance, a narrative use, and a place in the player's mental model.

## Production gates
A puzzle is ready only when:
- Its narrative purpose is written.
- Its clues come from at least two independent channels.
- Its solution can be reasoned from evidence without guessing.
- Failure is recoverable and does not block the story.
- It has been playtested blind by someone who has not seen the solution.
- It changes interpretation, access, pacing, or character—not merely a counter.

A dialogue branch is ready only when:
- The options sound like something Alex would actually say.
- The player can understand the emotional stakes without a morality label.
- Consequences are visible through character behavior or later callbacks.
- Canonical story beats remain intact unless a documented ending condition changes them.
