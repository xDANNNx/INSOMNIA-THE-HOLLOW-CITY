# INSOMNIA: THE HOLLOW CITY — Cinematic Direction & Animation Bible

> Adds cinematic direction without changing the canonical plot or dialogue in `docs/STORY_BIBLE.md`. Design is runtime-agnostic; the story bible currently names Godot 4. Do not assume a playable implementation already exists.

## 1. Cinematic identity

**Direction:** intimate psychological noir, restrained camera movement, expressive pixel animation and deliberate silence. Dialogues are staged scenes inside the game world, not static portraits with a text box.

**Locked visual rules**
- Canvas 640×360, 16:9, nearest-neighbour sampling and pixel-perfect camera.
- Four-color palette only: #D8E2DC, #9DB4C0, #5C6B73, #253237. Use palette swaps and ordered dithering, never extra colors or gradients.
- Hard silhouettes, sharp outlines, sparse animated light; no antialiasing, 3D rendering or sub-pixel camera movement.
- Camera coordinates and character movement snap to whole pixels.
- Cinematics are skippable after first viewing. Skipping never skips choices, clues, flags or state changes.

## 2. Shared cinematic system

### States
`Gameplay → CinematicLock → DialogueFocus → PlayerChoice (when needed) → ReturnToGameplay`.
Each scene supports pause/resume, skip, language switching, subtitles on/off and safe fallback if a voice file is missing.

### Dialogue performance
- Never leave both participants idle. The listener breathes, shifts weight and reacts to important lines.
- Speaker sequence: anticipation/in-breath → speaking loop → emphasis gesture → settle.
- Stylized lip sync uses 2–3 mouth poses keyed to syllable groups; phoneme-perfect animation is not required.
- Use a compact speaker label and bottom subtitle panel. When a close-up is on screen, avoid duplicating a large portrait.
- Character-specific AI-generated voices must retain distinct identity and delivery. Arabic and English are separately authored voice tracks. The global language setting selects interface, subtitles and matching dialogue audio together; do not live-translate or synthesize during play.
- If language changes mid-line, stop or finish the current line cleanly, then continue at the same dialogue node in the selected language.

### Camera grammar
- Wide: isolation and geography.
- Medium two-shot: conversation and power balance.
- Close-up: fear, denial, recognition; use sparingly.
- Insert: evidence, hands, mirror, monitor, clock, countdown.
- Subjective POV: hallucination using palette flicker, silhouettes and one-pixel offsets.
- Symmetrical locked frame: Kai/control/false certainty.
- Off-centre frame and negative space: Alex/uncertainty/unreliable memory.

### Character animation baseline
Every major character needs idle/breathing, walk, turn, look-at, talk (3 mouth poses), blink, flinch, fear, anger, exhaustion, hit/recoil, fall/recover and interaction. Add bespoke acting:
- **Alex:** hunched idle, eye rub, neck tension, trembling hands, defensive recoil, exhausted walk.
- **Kai:** upright idle, coat settle, cigarette gesture, head tilt, half-smile, mirrored combat.
- **Maya:** alert scan, folder presentation, guarded step, hesitant reach.
- **Vance:** controlled stance, evidence gesture, restrained frustration, weapon-lower micro-animation.
- **Dr. Cross:** laboured breathing, hand tremor, weak reach, warning gesture.
- **Marcus:** squared stance, command gesture, heavy advance.
- **The Hollows:** synchronized idle, synchronized turn, single-step advance, mask-facing pose.

Use anticipation, action and settle. Coat hem, tie, hair, cigarette smoke and hanging objects receive restrained secondary loops. Held poses are often more unsettling than constant motion.

## 3. Opening cinematic — “The City Doesn't Sleep”

**Length:** 90–120 seconds. Establish New-Veron, Alex's insomnia and the unreliable perspective. Do not reveal Kai's identity.

| Time | Framing / image | Animation / sound |
|---|---|---|
| 00:00–00:08 | Pure black; a tiny clock hand appears at centre. | Dry tick every few seconds; faint electrical hum. |
| 00:08–00:18 | Extreme close-up of Alex's open eye reflected in a dark window. | Eye barely moves. Reflected clock hand ticks backwards for one beat, then corrects. |
| 00:18–00:30 | Slow pan across New-Veron rooftops, power lines and OmniCorp tower. | One window goes dark. A train crosses the lower frame; its windows briefly resemble blank faces. |
| 00:30–00:42 | Alex's apartment, wide locked shot. Alex sits on the bed, small in frame. | He leans forward, rubs his face and checks the clock. Second hand jitters. |
| 00:42–00:53 | Mirror close-up as Alex washes his face and raises his head. | For one held beat, the reflection has Kai's round dark glasses and long-coat silhouette. Alex blinks; reflection normalizes. |
| 00:53–01:05 | Inserts: pill bottle, unpaid bill, OmniCorp ID, family photograph turned face-down. | Four hard cuts timed to clock ticks. Alex stops the clock; ticking continues for one extra beat. |
| 01:05–01:17 | Subway platform long shot. Alex stands alone as commuters pass. | Crowd loops asynchronously. Long-coated figure at far end disappears behind a passing train. |
| 01:17–01:28 | Low angle in OmniCorp lobby; Alex crosses beneath the tower's interior grid. | Fluorescent lights switch on sequentially ahead of him. |
| 01:28–01:40 | Four surveillance stills of Alex in different locations. | Different timestamps; one still shows him looking directly at camera. A shutter punctuates each cut. |
| 01:40–01:52 | Return to apartment mirror; slow push toward Alex's reflection. | Reflection holds eye contact a fraction too long. A second silhouette appears behind him, but the room is empty. |
| 01:52–02:00 | Black, then title: INSOMNIA: THE HOLLOW CITY. | Clock stops; one low impact. Subtitle: “Some things don't let you sleep.” Fade into playable Chapter 1 apartment. |

No spoken exposition. The Kai reflection is misdirection, not proof that Kai is physically present. Title lettering is narrow, severe, distressed pixel typography using the same palette. After the title, control returns to Alex and the first objective appears as a concise in-world prompt.

## 4. Chapter cinematics and dialogue staging

### Chapter 1 — Cadence of the Dead
**Morning routine / mirror:** Fixed wide shot; player performs washing, medication and dressing. Each interaction triggers a 1–2 second authored animation. At high Insomnia, the reflection lags by 1–2 frames. A Kai silhouette appears once, without dialogue.

**Maya outside Dr. Cross's clinic:** Rain in vertical pixel streaks. Start wide with the clinic between Alex and Maya. On “ملف مريض يُدعى أ. ميرسر”, cut to the folder; Maya's thumb tightens and Alex freezes. At his denial, close on his eye, then return to a two-shot with more negative space. On the Insomnia increase, duck rain and leave a low pulse, then restore ambience.

**Apartment explosion / Kai introduction:** Do not linger on the blast. Use a pale flash, two-frame silhouette, short camera shake and hard cut to the street. Alex crawls from smoke; Kai is framed in a stable medium shot, cigarette ember using the lightest palette tone. Kai is upright and relaxed; Alex hunched and off-centre. During “أنا الشخص الذي كنت تتمنى أن تكونه”, Kai steps into foreground and briefly occludes Alex. Hold a wide two-shot for two seconds after “اضربني”, then blend directly into the tutorial brawl.

### Chapter 2 — The Seven Rules
**Basement awakening:** Camera at metal-table height. Alex wakes in foreground, Kai opposite. Hanging lamp swings slowly, creating a repeating light/dark pattern through palette swaps. During Kai's rules speech, insert empty chair, taped floor mark, wrapped fist, masked crowd and locked door; do not invent or rewrite rules.

**Marcus dialogue:** Frame Alex and Kai in one composition, Kai near the edge. On “لماذا تتحدث إلى الزاوية المظلمة؟”, cut to Marcus's POV: Alex appears to speak to empty space. Hold Marcus's confusion for one beat; Kai remains visible only to the player.

**Sabotage aftermath:** Distant skyline with selected windows going dark; cut to the basement crowd, then Alex's uneasy hands. Emphasize consequences and doubt, not spectacle.

### Chapter 3 — Project Ash
**Blackout / chase:** At Alex's desk, his head dips; cut to black for 8–12 frames, then resume inside the moving car. Kai sits in the passenger seat from Alex's viewpoint, unnaturally calm while Alex's hands shake. Keep chase effects brief and readable.

**Vance interrogation:** Symmetrical room. Vance is controlled and still; Alex's micro-movements grow. Each physical clue gets a one-second insert. On “شخصاً واحداً فقط”, show surveillance footage of Alex alone—never Kai. Finish with alternating one-pixel edge shifts, then restore control.

### Chapter 4 — The Web of Lies
**Maya's safehouse:** Closer framing and quieter sound create intimacy without adding warm colors. Maya places evidence on the table one item at a time; each item gets a tactile insert. Alex avoids eye contact; Maya watches his hands.

**Dr. Cross revelation:** Wide abandoned hospital basement, single hanging lamp, Marcus silhouette at edge. After Marcus is defeated, camera stays low as Cross sits against the wall. On “كاي ليس شخصاً من لحم ودم”, cut to an empty chair and hold. On “أنت من أحرق شقتك”, show fragmented inserts—Alex's hand, receipt, apartment door, flash—without inventing new events. Maya cautiously steps toward Alex; he recoils; scene breaks into playable escape.

### Chapter 5 — Hunting Ghosts
**Metro hallucination / Kai:** Tunnel lights switch off in sequence behind Alex. Kai appears ahead, then in a train-window reflection. Keep Kai calm in medium close-up while the tunnel subtly changes perspective. On “انظر حولك”, reveal faceless Hollows motionless on both platforms. On “أنا من يقود هذا الجسد”, Alex's reflection moves independently for two frames. A passing train separates them; Kai is gone when it clears.

**Three-site race:** Give each site a 2–3 second establishing shot with a unique loop: power lights, antenna sway, warehouse drip. Objective interactions are short in-game vignettes, never long cutaways.

### Chapter 6 — Betrayal in the Pit
**Assembly:** Reveal rows of masked silhouettes from behind Alex, all facing the platform. His walk to the platform is player-controlled; crowd parts in synchronized animation. During his cancellation order, the crowd remains completely still.

**Marcus's response:** On “لا يمكننا فعل ذلك”, Marcus alone steps forward; camera narrows to a two-shot. During the quoted final rule, intercut brief fragments of yesterday's Alex giving the order, framed from behind. On the final words, the crowd takes one synchronized step, then control transitions into the survival brawl.

### Chapter 7 — Ascending into Hell
**Tower ascent:** Use floor indicators, emergency lights and elevator doors to transition between floors. Keep player control between short scripted beats. Each floor has a distinct ambient loop. Show Maya's distraction in a brief split perspective—Maya outside security, Alex inside—not a long cutaway.

**Vance at floor 20:** Vance foreground, stairwell behind him; Alex stops at a fixed distance. No combat camera or dramatic shake. On “جزء مني فعل ذلك”, Alex looks at his own hand; Vance lowers his weapon by a few pixels, not fully. Vance steps aside; control returns immediately.

### Chapter 8 — The Mirror Fracture
**Control room / boss:** Start in a perfectly symmetrical wide shot. Kai stands beside the console; countdown reads 04:59. Cut to monitors showing Alex alone, striking empty air. Boss Kai mirrors Alex's moves with a slight delay. As the fight progresses, Kai's animation destabilizes while Alex remains grounded.

**Final revelation:** On “المسدس... في يدي”, insert Alex's hand holding the weapon; Kai is absent from the reflection. On “أنا مجرد الاسم”, align Alex and Kai in the mirror for one held frame. After the canonical gunshot event, avoid graphic detail: hard cut to black, muffled impact, still frame of Alex breathing. Distortion ceases in layers—offset, flicker, ambience—then Insomnia reaches 0.

## 5. Ending cinematics

### The Awakening
Alex enters the shutdown code with shaking fingers; countdown stops at the final two seconds as stated in the story. Maya and Vance enter only after shutdown. Hospital epilogue is a locked wide shot; sunrise is implied by a slow palette swap to the lightest existing tone. Maya holds Alex's hand; he closes his eyes. No victory fanfare.

### City of Ash
Kai's smile returns through Alex's face; mirror composition shows only one person. Alex drops the controller; cut to distant tower silhouettes and citywide blackout. Avoid explicit mass-casualty imagery. End on the canonical basement rule text.

### The New Phantom
Match-cut a train window in New-Veron to another city six months later. Alex/Kai stands still at the far end of the platform; a sleepless young man enters. Deliver the canonical final line. Train doors close; the reflection remains after the figure disappears. Cut to black.

## 6. Reusable animation and effects library

**Performance clips:** `idle_breath`, `idle_exhausted`, `look_left_right`, `head_turn`, `blink_slow`, `talk_neutral`, `talk_emphasis`, `listen_tense`, `listen_confused`, `flinch_small`, `flinch_hard`, `anger_restrained`, `fear_hold`, `hand_tremble`, `stagger`, `fall`, `recover`, `interact_evidence`, `mirror_react`.

**Environmental loops:** clock hand, fluorescent flicker, rain, puddle ripple, train windows, subway lights, hanging lamp, cigarette smoke, monitor scanline, paper movement, loose cable, emergency light, elevator indicator, distant tower windows. All loops must be seamless and nearest-neighbour safe.

**Insomnia FX:** one-pixel horizontal offset; two-frame palette swap between existing tones; denser edge dithering; delayed reflection; silhouette persistence; audio ducking and clock pulse. Scale intensity with Insomnia and avoid stacking every effect at once.

## 7. Data contract

Each scene stores `scene_id`, `chapter_id`, `trigger_id`, `skippable`, `one_time`, `required_flags`. Timeline beats store `time_or_wait`, `camera_action`, `actor_action`, `dialogue_node`, `audio_cue`, `vfx_cue`, `next_beat`. Dialogue nodes use stable IDs and separate Arabic/English text and voice-asset references. Character voice IDs remain stable across chapters. Scene completion writes state once; re-entry cannot duplicate clues or trust changes. On exit, restore the correct gameplay spawn, camera bounds and input state.

## 8. Acceptance checklist

- [ ] Intro plays on new game, is skippable, and never repeats unless New Game is selected.
- [ ] All eight chapters have authored camera beats, character acting and dialogue staging.
- [ ] Canonical dialogue and story outcomes remain unchanged.
- [ ] Kai never appears in surveillance footage or as a physical person to other characters.
- [ ] Every dialogue has speaker and listener animation; static portraits alone are insufficient.
- [ ] Arabic/English global setting switches UI, subtitles and matching authored voice track.
- [ ] Missing audio never blocks progression; subtitles provide fallback.
- [ ] All scenes work at 640×360 with pixel-perfect camera and four-color palette.
- [ ] Skip, pause, resume, save/load and scene re-entry preserve state.
- [ ] All three endings have distinct closing cinematics.
