# Module 3 — Construct 3 Event Sheet Implementation Blueprint
## INSOMNIA: THE HOLLOW CITY

**Status:** build specification only; not a native .c3p project or tested playable build.  
**Story authority:** docs/STORY_BIBLE.md  
**Data source:** data/dialogue_and_quests.json  
**Layout contract:** docs/MODULE_02_LAYOUT_ARCHITECTURE.md  
**Viewport:** 640×360 | **Projection:** 2.5D oblique isometric | **Input:** keyboard + touch

This module converts the approved story and data into deterministic Construct 3 event logic. Build shared systems first, then chapter events. Keep story-specific logic out of the Player movement sheet.

---

## 0. Required Construct 3 objects

Add these built-in objects:

- **Sprite:** Player, NPC, Enemy, KaiApparition, WorldProp, Door, Evidence, SecurityCamera, InteractPrompt, JoystickBase, JoystickKnob, BtnInteract, BtnAttack, BtnDodge, DialoguePanel, DialoguePortrait, ChoiceButtonA, ChoiceButtonB, HUDInsomniaBar, HUDHealthBar, HUDStaminaBar, HUDChapterText, HUDClueText, HUDAlertText, CountdownText, CCTVPanel, MirrorOverlay.
- **Tilemap:** GroundMap, RoadMap, InteriorMap, CollisionMap.
- **Input:** Keyboard, Touch, Mouse.
- **Data:** StoryData (JSON), RuntimeFlags (Dictionary), CollectedEvidence (Dictionary), DialogueState (Dictionary).
- **Other:** Browser and Audio.

Use the layer stack in Module 2. HUD, dialogue and touch layers must have parallax 0,0. Player, NPCs and enemies belong on World_Actors.

### Global variables

Create all variables from the JSON global_variables section, plus:

| Name | Type | Initial | Purpose |
|---|---|---:|---|
| GameStarted | Boolean | false | initialization guard |
| CurrentQuestID | Text | empty | active quest |
| CurrentObjectiveIndex | Number | 0 | objective cursor |
| CurrentDialogueID | Text | empty | active dialogue |
| DialogueLineIndex | Number | 0 | dialogue line cursor |
| DialogueOpen | Boolean | false | locks gameplay input |
| ChoiceOpen | Boolean | false | locks gameplay input |
| InteractPressed | Boolean | false | one-shot interaction latch |
| AttackCooldown | Number | 0 | attack repeat protection |
| DodgeCooldown | Number | 0 | dodge repeat protection |
| InvulnerabilityTimer | Number | 0 | hit immunity window |
| CurrentFloor | Number | 0 | tower floor tracker |
| CountdownSeconds | Number | 299 | final countdown, 04:59 |
| CountdownRunning | Boolean | false | countdown state |
| CCTVRevealed | Boolean | false | final twist state |
| BossPhase | Number | 0 | Kai phase |
| EnemyWave | Number | 0 | Chapter 6 wave |
| EnemiesAlive | Number | 0 | wave completion |
| CurrentEnding | Text | empty | selected ending |

Player instance variables: Facing (text), MoveX (number), MoveY (number), IsMoving (boolean), IsAttacking (boolean), IsDodging (boolean), IsHidden (boolean), HitFlash (number).

Enemy instance variables: EnemyType (text), Health (number), State (text: patrol), AlertLevel (number), AttackRange (number), LastKnownX (number), LastKnownY (number), PatrolIndex (number), CanSeePlayer (boolean).

Evidence instance variables: EvidenceID (text), ClueValue (number, default 1), Collected (boolean, default false), RequiredFlag (text).

---

## 1. Event sheet map

Create these Event Sheets:

- ES_00_Bootstrap
- ES_01_Player
- ES_02_Touch
- ES_03_Interaction
- ES_04_Dialogue
- ES_05_Quests
- ES_06_Insomnia
- ES_07_Combat
- ES_08_StealthAI
- ES_09_SaveLoad
- ES_CH01_Cadence through ES_CH08_Mirror
- ES_ENDINGS

Include shared sheets in all relevant layouts. Chapter sheets should only run for their matching CurrentChapter.

---

## 2. ES_00_Bootstrap — initialization

**Event 1 — first start**
- Condition: System → On start of layout.
- Sub-event: GameStarted = false.
- Actions: GameStarted = true; Insomnia = 60; Trust_Maya = 35; Influence_Kai = 50; Suspicion_Vance = 0; Clues_Collected = 0; Alerts = 0; Health = 100; Stamina = 100; CurrentChapter = 1; CurrentDayPhase = "day"; ApartmentReportChoice = "undecided"; CurrentQuestID = "Q01_APARTMENT_ROUTINE"; CurrentObjectiveIndex = 0.
- Call Quest_Start(CurrentQuestID).

**Event 2 — each layout entry**
- Condition: System → On start of layout.
- Actions: DialogueOpen = false; ChoiceOpen = false; Player.IsAttacking = false; Player.IsDodging = false; Scroll to Player; refresh HUD; show touch controls only after touch input is detected.

**Event 3 — safety clamps**
- Condition: System → Every tick.
- Actions: clamp Insomnia, Trust_Maya, Influence_Kai and Suspicion_Vance to 0–100; Clues_Collected to 0–25; Health and Stamina to 0–100; refresh HUD.

**Event 4 — maximum police suspicion**
- Conditions: Suspicion_Vance >= 100; RuntimeFlags does not contain VANCE_MAX_ALERT.
- Actions: add VANCE_MAX_ALERT once; set active Police enemies to chase; trigger the current layout pursuit encounter once.

**Event 5 — chapter transition function**
- Function ChangeChapter(chapterNumber, layoutName).
- Actions: set CurrentChapter; clear CurrentQuestID; reset objective cursor; go to layoutName; use a named spawn marker to position Player.

---

## 3. ES_01_Player — isometric movement and Y-sort

Use a custom movement vector so screen-axis movement matches the 2:1 isometric ground plane. Do not combine this transform with an additional isometric behavior that rotates movement a second time.

**Event 1 — read keyboard**
- Condition: Every tick.
- Actions: inputX = Right key minus Left key; inputY = Down key minus Up key.

**Event 2 — touch vector**
- Condition: TouchJoystick.Active = true.
- Actions: use the joystick signed vector as inputX/inputY when its magnitude is above 0.1.

**Event 3 — isometric transform**
- Condition: Every tick; DialogueOpen = false; ChoiceOpen = false.
- Actions: isoX = (inputX - inputY) × PlayerMoveSpeed; isoY = (inputX + inputY) × PlayerMoveSpeed × 0.5; set Player.MoveX/MoveY; move Player by isoX × dt and isoY × dt.
- Collision: move X and Y separately; if Player overlaps CollisionMap or SolidWorld, revert only the axis that caused overlap.
- Set Player.IsMoving when input magnitude exceeds 0.1.

**Event 4 — facing and animation**
- Condition: Player.IsMoving = true.
- Actions: map the input vector to the nearest of eight facing directions; play the matching walk animation.
- Else: play idle animation for current Facing.

**Event 5 — Y-sort**
- Condition: Every tick.
- Action: sort Player, NPCs and Enemies by their world Y coordinate within World_Actors. Do not include HUD or UI objects.

**Event 6 — camera**
- Condition: Every tick.
- Actions: Scroll to Player; snap camera position to whole pixels when pixel rounding is enabled.

Test all eight directions, collision edges, and foreground occlusion before adding combat.

---

## 4. ES_02_Touch — iPhone controls

Touch_Controls layer parallax must be 0,0. Position the joystick and buttons relative to the viewport, not the world.

**Joystick start**
- Condition: Touch begins on JoystickBase.
- Actions: set TouchJoystick.Active = true; store initial touch position; show knob.

**Joystick movement**
- Condition: joystick active and matching touch is moving.
- Actions: calculate dx/dy from initial point; clamp vector length to joystick radius; set VectorX = dx/radius and VectorY = dy/radius; move knob within the base.

**Joystick release**
- Condition: matching touch ends.
- Actions: Active = false; VectorX = 0; VectorY = 0; return knob to center.

**Buttons**
- BtnInteract touched: set InteractPressed = true.
- BtnAttack touched: call Player_Attack.
- BtnDodge touched: call Player_Dodge.
- Reset InteractPressed after the interaction scan so one touch creates one interaction.

Test in iPhone Safari in portrait and landscape. Controls must remain fixed to screen and never cover dialogue choices.

---

## 5. ES_03_Interaction — prompts, interactions and doors

**Prompt**
- Every tick: find nearest enabled interactable within 28 pixels of Player; show InteractPrompt at target; otherwise hide it.

**Interact**
- Conditions: InteractPressed = true; DialogueOpen = false; ChoiceOpen = false.
- Actions: pick nearest target in range; call Interact_ByID(target ID); set InteractPressed = false.

**Door**
- If Locked = false and RequiredQuest is complete: go to TargetLayout and use the matching spawn marker.
- If Locked = true or RequiredQuest is incomplete: show the authored locked message and remain in the current layout.
- Never spawn Player inside a collision polygon.

---

## 6. ES_04_Dialogue — JSON-driven dialogue

Important data audit: the current JSON has chapter quests, story beats and ending rules, but it does not yet contain the complete dialogue line text. The nine supplied dialogue sequences must be added as records before dialogue content can be called complete. Preserve their exact Arabic wording in STORY_BIBLE.md.

Recommended dialogue record:
- id: stable ID, e.g. D01_CLINIC_MAYA
- lines: array of objects with speaker and text
- choices: optional array with id, label, effects and next

**Start dialogue**
- On NPC interaction: set CurrentDialogueID from NPC.DialogueID; DialogueLineIndex = 0; DialogueOpen = true; show DialoguePanel; call Dialogue_ShowLine.

**Dialogue_ShowLine function**
- Read the selected dialogue line from StoryData.
- Set portrait from speaker ID; set text; reset typewriter index.
- While typing, reveal a bounded number of characters per second.
- Confirm while typing: reveal full line. Confirm after typing: increment line index.
- If another line exists, show it. If choices exist, set ChoiceOpen = true and show choices. Otherwise close dialogue and call Dialogue_Completed.

**Choice resolution**
- On choice click: apply only the effects stored in that choice; clamp variables; write the selected choice flag once; continue to next dialogue or complete.
- While DialogueOpen or ChoiceOpen, disable movement, attacks, dodges and enemy damage.

---

## 7. ES_05_Quests — objective state machine

Use Dictionary keys:
- Q_<questID>_STARTED
- Q_<questID>_DONE
- OBJ_<objectiveID>

**Quest_Start(questID)**
- Set CurrentQuestID; CurrentObjectiveIndex = 0; mark quest started; activate first objective; update objective HUD.

**Objective_Complete(objectiveID)**
- If not already complete: mark complete; advance objective index; activate next objective.
- If no objectives remain: call Quest_Complete(CurrentQuestID).

**Quest_Complete(questID)**
- Mark complete once; unlock next quest from StoryData; trigger chapter transition only after the final chapter quest.

**Evidence pickup**
- Condition: Player interacts with Evidence; Evidence.Collected = false.
- Actions: set Collected = true; if CollectedEvidence does not already contain EvidenceID, add it and add ClueValue to Clues_Collected; update HUD; complete matching objective.
- Evidence cannot be collected twice.

**Detection alerts**
- Increment Alerts only on the transition from undetected to fully detected. Never add Alerts every tick. Alerts is cumulative and never decreases.

---

## 8. ES_06_Insomnia — hallucination presentation

Insomnia bands:
- 0–34: stable image, no ambient apparition.
- 35–59: occasional peripheral flicker and rare Kai silhouette.
- 60–74: mirror/edge apparitions and low-intensity noise.
- 75–89: stronger edge jitter and possible Phantom_Hollows.
- 90–99: frequent false silhouettes and dialogue distortions.
- 100: maximum effect band; never exceed 100.

**Event logic**
- Every tick: select pixel-art FX preset from the current band.
- At authored intervals while Insomnia >= 60: spawn an apparition at a valid marker outside immediate collision range; assign lifetime; destroy after its authored beat.
- If Insomnia < 60: destroy ambient hallucinations, but never destroy a story-critical apparition before its beat completes.
- Change Insomnia only at authored story beats and choices, not randomly.

Authored values: Chapter 1 start 60, clinic 68, tutorial completion 35; Chapter 3 footage reveal 82; Chapter 4 85; Chapter 5 90; Chapter 6 92; Chapter 7 95; Chapter 8 99 before the reveal, then 0 after Kai disappears.

---

## 9. ES_07_Combat — melee, dodge and boss logic

**Player_Attack function**
- Preconditions: Health > 0; Stamina >= 8; AttackCooldown <= 0; no dialogue/choice.
- Actions: subtract 8 Stamina; set IsAttacking; set AttackCooldown = 0.35; activate a short facing-direction hitbox; damage overlapping valid Enemy instances; disable hitbox at animation end; reset IsAttacking and cooldown.

**Player_Dodge function**
- Preconditions: Stamina >= 18; DodgeCooldown <= 0.
- Actions: subtract 18 Stamina; set IsDodging; set InvulnerabilityTimer = 0.22; move a short distance along Facing while respecting collision; set DodgeCooldown = 0.8; end dodge after the authored window.

**Regeneration and damage**
- Regenerate Stamina while not attacking or dodging, capped at 100.
- Enemy hit applies damage only when InvulnerabilityTimer <= 0.
- Health <= 0 disables input and triggers the current checkpoint retry. Story variables must survive combat retry.

**Boss state machine**
- States: intro, approach, telegraph, attack, recover, stagger, defeated.
- Telegraph every attack with a readable animation; attack only after telegraph; allow dodge/counter during recovery.
- Change phases from authored Health thresholds, not random instant kills.

---

## 10. ES_08_StealthAI — guards and cameras

Guard states:
- patrol: follow authored waypoints.
- investigate: move to LastKnownX/Y.
- chase: pursue while line of sight remains.
- search: inspect last known position for a fixed duration.
- return: resume PatrolIndex route.

Detection sequence:
1. Check range.
2. Check facing cone.
3. Check line of sight against solid walls.
4. Increase detection meter only while visible and not inside a valid hiding zone.
5. At full detection, increment Alerts once, set chase state and increase Suspicion_Vance.

Camera detection uses its authored cone and obstruction test. Sabotage disables only the camera with the matching objective ID. Guards and cameras must never detect through solid walls. Give a warning state before full detection and decay partial detection when sight is broken.

---

## 11. Chapter event sheets

### ES_CH01_Cadence

**Apartment routine**
1. Apartment start with CurrentChapter = 1: set Insomnia = 60; start Q01_APARTMENT_ROUTINE.
2. Sink interaction completes wash_face.
3. Pill bottle interaction completes take_sleeping_pills and sets PILLS_TAKEN.
4. Wardrobe interaction completes dress_for_work and unlocks apartment exit.
5. Mirror trigger after routine: show Kai flash once; set CH01_MIRROR_SEEN.

**OmniCorp report choice**
1. Henderson interaction starts D01_HENDERSON_REPORT.
2. After dialogue, show C01_REPORT_CHOICE.
3. Forged: ApartmentReportChoice = forged; Influence_Kai += 5; set REPORT_FORGED; complete report quest.
4. Refused: ApartmentReportChoice = refused; Trust_Maya += 5; set REPORT_REFUSED; complete report quest.
5. Do not invent a third choice.

**Clinic and fire**
1. Clinic trigger starts D01_CLINIC_MAYA.
2. After final line: Insomnia = 68; unlock fire sequence.
3. Fire trigger disables combat, plays evacuation, moves Player to street spawn, then starts D01_KAI_RUINS.
4. After Kai's invitation: start tutorial brawl.

**Tutorial brawl**
1. Punch, block and dodge inputs complete their respective objectives.
2. When all three are complete, complete the scripted spar; do not treat it as a lethal fight.
3. Set Insomnia = 35; complete Q01_TUTORIAL_BRAWL; unlock Basement door; transition to Chapter 2.

### ES_CH02_SevenRules

1. Basement start: activate Q02_BASEMENT_INTRO; play wake-up beat and D02_BASEMENT_KAI.
2. Marcus interaction starts D02_MARCUS_CORNER, including his question about Alex speaking to a dark corner.
3. OmniCorp archive entry activates Q02_OMNICORP_DOCUMENTS; guards and cameras become active.
4. Take water-pollution documents, then interact with disc reader to complete copy_files_to_disc.
5. Financial district entry activates Q02_FINANCIAL_BLACKOUT.
6. Each transformer has a unique ID; mark each sabotaged once; complete only when every authored transformer is disabled.
7. Paint Ash symbol at the bank mural point; complete chapter and transition to Chapter 3.

### ES_CH03_ProjectAsh

1. Office blackout trigger sets Insomnia = 75; transition to driving pursuit layout.
2. Police cars pursue along route markers; reach Metro_Tunnels exit to complete escape. Capture retries from chase checkpoint without resetting evidence or relationship values.
3. Vance interview starts D03_VANCE_INTERROGATION and freezes player movement.
4. After camera-footage line: set Insomnia = 82; increase Suspicion_Vance by authored amount; set CCTV_ALEX_ALONE; unlock Chapter 4.

### ES_CH04_WebOfLies

1. Reach Maya safehouse; start D04_MAYA_SAFEHOUSE; set MayaSafehouseUnlocked only after help is accepted.
2. Hospital entry activates Q04_RESCUE_CROSS; enable patrols and hiding zones.
3. Finding Cross starts D04_CROSS_RESCUE and Marcus boss intro.
4. Marcus defeat sets MarcusDefeated = true and unlocks Cross restraints.
5. Free Cross; start D04_CROSS_REVELATION.
6. Desk receipt interaction adds E_CROSS_EXPLOSIVES_RECEIPT once; set Insomnia = 85; unlock Chapter 5.

### ES_CH05_HuntingGhosts

1. Review Cross files: reveal five target-tower markers; set Insomnia = 90.
2. Activate Power Station, Communications Tower and Explosives Warehouse missions.
3. Each device has a unique ID and a short timing/puzzle interaction. Success marks that device complete once.
4. When all three primary sites are disarmed, set ZeroDayDisarmed = true for those primary devices only. Do not imply all five tower charges are already disabled.
5. Start D05_KAI_METRO_HALLUCINATION in the tunnel; Kai apparition cannot be attacked or used as a physical blocker.

### ES_CH06_BetrayalInThePit

1. Basement entry activates Q06_GET_BOMB_MAP; storage interaction grants Bomb Map and Code Case flags.
2. Platform trigger starts D06_MARCUS_BETRAYAL; after dialogue lock exits and spawn wave 1.
3. When EnemiesAlive = 0 in wave 1, spawn wave 2.
4. When wave 2 is cleared, Marcus enters boss intro.
5. Marcus defeat sets MarcusDefeated; allow Code Case pickup; unlock emergency exit.
6. Preserve story variables on retry; complete chapter and transition to Chapter 7.

### ES_CH07_AscendingIntoHell

1. Tower exterior starts Maya diversion and Q07_TOWER_ASCENT.
2. Floor progression uses stair/elevator trigger zones; update CurrentFloor only after crossing the correct trigger.
3. At floor 20, pause combat and start D07_VANCE_FLOOR20.
4. Set VancePersuaded only if the explicit persuasion branch succeeds.
5. Preserve the dialogue's 12-minute statement and Vance's 10-minute deadline; do not silently resolve the discrepancy.
6. Grant control-room access and transition to Chapter 8.

### ES_CH08_Mirror

1. Tower_Control_Room entry: Insomnia = 99; CountdownSeconds = 299; CountdownRunning = true; start D08_KAI_FINAL.
2. Every second while running: CountdownSeconds -= 1; display mm:ss.
3. At zero without a committed ending: trigger countdown failure/checkpoint.
4. Kai boss mirrors Player attack/dodge patterns with a short delay.
5. At final boss phase: activate CCTVPanel; set CCTVRevealed = true; hide Kai in the CCTV feed while Player's real movement remains visible.
6. Start D08_IDENTITY_REVEAL; after the last line play the fixed non-interactive cheek-wound cutscene.
7. After Kai disappears: set Insomnia = 0; unlock ending console.

---

## 12. ES_ENDINGS — condition priority

Evaluate once at the ending console. Write CurrentEnding before playing a cutscene. Priority preserves the secret ending:

1. **The New Phantom:** Alerts = 0 AND Clues_Collected = 25 AND SecretStealthRunComplete = true.
2. **The Awakening:** Clues_Collected > 18 AND Trust_Maya > 75 AND CountdownStopped = true.
3. **City of Ash:** Influence_Kai > 80 AND VancePersuaded = false.
4. If none match, use a checkpoint/failure outcome. Do not invent a fourth canonical ending.

**Secret ending**
- CurrentEnding = ENDING_NEW_PHANTOM.
- Play bomb-disarm/escape/six-months-later/train-station sequence.
- Display exact line: «هل تعلم لماذا لا تستطيع النوم؟»
- Cut to black.

**True ending**
- CurrentEnding = ENDING_AWAKENING.
- Accept shutdown code in the final two-second window before zero; set CountdownStopped = true and stop countdown.
- Play Maya/Vance arrival, surrender, hospital sunrise and sleep.

**Tragic ending**
- CurrentEnding = ENDING_CITY_OF_ASH.
- Play Kai merge, Vance entry, detonator throw, five tower explosions and city blackout.
- Display «القاعدة الأولى: لا تتحدث عن القبو».

**Countdown failure**
- If CountdownSeconds <= 0 and CountdownStopped = false: play failure state or reload the last chapter checkpoint. The canonical tragic ending still requires its own conditions.

---

## 13. ES_09_SaveLoad — checkpoint state

Save only serializable state: chapter, layout, spawn marker, story variables, completed quest/objective flags, collected evidence IDs, choice flags, Alerts and checkpoint ID. Never save Sprite instances or object references. Rebuild world actors from layout data after loading. Create checkpoints at chapter ends and before boss encounters. A new game resets variables to JSON defaults.

---

## 14. Build and acceptance order

Build in this order:
1. Test room: movement, collision, Y-sort and touch.
2. Interaction and one NPC dialogue.
3. Quest state machine and one evidence pickup.
4. Insomnia bands and one scripted apparition.
5. One guard and one camera with edge-triggered alert.
6. Player combat and one Hollow enemy.
7. Complete Chapter 1 from apartment to basement door.
8. Chapter 2 infiltration, then Chapters 3–8 using the shared systems.
9. Test all three ending conditions with controlled variable values.
10. Test mobile Safari performance, then desktop browser.

Acceptance checklist:
- [ ] Eight-direction movement has no diagonal speed spike.
- [ ] Collision blocks walls and buildings.
- [ ] Y-sort works for actors and props.
- [ ] Touch controls stay fixed to screen.
- [ ] Interaction triggers once per press.
- [ ] Dialogue pauses and resumes gameplay.
- [ ] Choice effects apply once and are clamped.
- [ ] Evidence cannot be collected twice.
- [ ] Alerts increment once per detection incident.
- [ ] Guards cannot see through walls.
- [ ] Boss attacks have telegraphs and recovery windows.
- [ ] Insomnia bands match thresholds.
- [ ] CCTV reveal shows Alex alone.
- [ ] Each ending can be triggered independently.
- [ ] Project opens and runs in Construct 3 before claiming a playable build.

---

## 15. Story and data issues that must remain visible

- Chapter 7 intentionally retains Alex's 12-minute statement and Vance's 10-minute deadline.
- Chapter 5 threatens five towers, while the three current playable primary-site objectives cover Power Station, Communications Tower and Explosives Warehouse. Represent the other two tower charges in the overall threat map/finale; do not claim the three primary sites alone disarm all five.
- STORY_BIBLE.md contains the nine dialogue sequences. JSON 1.0 does not yet contain their full text; add dialogue records before runtime dialogue is content-complete.
- The final wound scene is a fixed narrative cutscene, not an interactive weapon mechanic.

**Completion definition:** this is a detailed build-ready event logic specification. It does not prove that a native Construct 3 project has been assembled, imported, opened or playtested.
