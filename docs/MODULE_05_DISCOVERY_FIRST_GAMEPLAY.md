# Module 5 — Discovery-First Gameplay & Mystery Direction

## Design decision
INSOMNIA is an exploration-led psychological thriller. It does not issue direct hints, waypoint markers, quest arrows, glowing interactables, floating object names, or objective checklists. Players infer what matters by observing spaces, noticing contradictions, testing interactions, and remembering details. This is a core design rule.

## Player experience goals
1. Curiosity before instruction: locations contain visual, audio, and narrative details that invite inspection without telling the player what to do.
2. Inference before confirmation: players connect clues and form theories; later evidence may confirm, complicate, or disprove them.
3. Uncertainty with fairness: important clues use consistent environmental language. Ambiguity must never become arbitrary obscurity.
4. Consequences without quest bookkeeping: choices alter relationships, access, evidence, and later scenes. No story-task progress percentages.
5. The city is the guide: lighting, architecture, sound, NPC routines, graffiti, broken infrastructure, and repeated symbols quietly suggest routes and connections.

## Prohibited guidance patterns
- No “Go to X”, “Find Y”, or “Complete Z” objective text during play.
- No minimap route, waypoint, compass marker, breadcrumb trail, or floating exclamation mark.
- No glowing outlines, pulsing collectibles, interaction icons over every usable object, or permanent object labels.
- No tutorial pop-ups that explain a puzzle solution or identify the next action.
- No NPC dialogue that simply restates the objective.
- No automatic camera pan that gives away a clue except in deliberate authored cinematics.

## Allowed feedback
- Brief diegetic reactions after meaningful discoveries: a notebook entry, changed dialogue, a sound cue, or a changed environmental state.
- Subtle sound and animation language: relay hum, flickering light, distant train, muffled conversation, or footsteps.
- Optional journal entries record only what Alex actually observed; they must not interpret clues or prescribe the next step.
- Accessibility settings may adjust interaction contrast, text size, and control references without revealing solutions.

## Environmental clue grammar
Every critical progression gate must have at least two fair signals chosen from:
- Visual: unusual wear, displaced furniture, repeated symbols, light under a door, a cable leading somewhere, disturbed surfaces.
- Audio: mechanical rhythm, muffled conversation, electrical buzz, interrupted train announcement.
- Behavioral: an NPC looks toward a place, repeats a routine, avoids a subject, or changes route when observed.
- Narrative: a phrase, receipt, photograph, report discrepancy, or contradiction with earlier testimony.

Do not make every clue a collectible. Avoid one universal clue visual language.

## Chapter 01 application
### Alex's apartment
No checklist for the morning ritual. The sink, medication, clothes, mirror, cold tea, unopened mail, overdue notice, and unmade bed communicate Alex's condition. The delayed reflection is an anomaly, not a marked interaction point.

### OmniCorp
Report discrepancies are visible in the document and Henderson's evasive phrasing. Neither report choice is labeled morally correct. The player reads the room and decides.

### Clinic
Maya is not marked as a quest giver. Her notes, attention, and the missing file create curiosity. “A. Mercer” is evidence, not a tooltip.

### Fire and basement
Fire is communicated through changing light, smoke silhouettes, crackling sound, and blocked familiar routes. Kai's invitation is unsettling, not a navigation instruction. Combat practice is learned by observing his stance and testing controls.

## Interaction and UX rules
- Interactables have no floating labels or permanent markers.
- Context-sensitive interaction uses a forgiving proximity radius. Failed interactions do not scold the player.
- Touch interaction remains available as a neutral control, not a contextual hint.
- Desktop control references live in pause/settings, not as a gameplay banner.
- Important objects remain legible through composition, silhouette, contrast, and placement rather than glow effects.
- Never hide a required clue behind pixel-perfect clicking. Use forgiving proximity and multiple signals.

## Mystery pacing and clue integrity
- Each chapter introduces a central question, then complicates it with at least two contradictory pieces of evidence.
- Red herrings must be explainable in retrospect.
- Optional clues enrich interpretation; basic progression must not depend on one missable pixel.
- Repeated motifs (mirrors, ash marks, missing records, electrical hum, the number 40) gain meaning over time.
- Do not confirm Kai's nature too early. NPC reactions and camera evidence create doubt before Chapter 08.
- Preserve the unreliable narrator: distinguish Alex's perception from objective environmental evidence.

## Prototype changes
- Removed the objective banner and persistent keyboard hint from the Chapter 01 browser prototype.
- Removed floating interactable labels/markers.
- Failed interactions are silent instead of displaying an unavailable-action message.
- Kept controls functional and brief feedback only after meaningful actions.

## Acceptance criteria
- A first-time player can explore without being told the next task.
- No gameplay screen contains a direct objective sentence or waypoint.
- Critical progression remains fair through multiple environmental signals.
- Optional clues enrich interpretation but do not gate basic completion.
- Players can describe discoveries in their own words rather than repeating tutorial instructions.
- Mystery raises questions before answering them.
