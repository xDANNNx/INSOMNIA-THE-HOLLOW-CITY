# Module 2 — Construct 3 Layout Architecture
## INSOMNIA: THE HOLLOW CITY

**Companion data:** `data/dialogue_and_quests.json`  
**Story authority:** `docs/STORY_BIBLE.md`  
**Viewport:** 640x360 | **Projection:** 2.5D oblique isometric

---

## 1. Layout strategy

Use reusable location layouts and chapter-specific variants rather than creating a completely new layout for every mission. The five core layout families are Apartment, OmniCorp, Basement, City_Streets and Tower. Chapter progression is controlled by quest state and event sheets.

### Core layouts

| Layout name | Purpose | Chapters |
|---|---|---|
| Apartment | Alex's apartment, morning routine, mirror apparition and fire transition | 1 |
| City_Streets | C-4 street, clinic exterior, financial district, curfew streets and alleys | 1–7 |
| Metro_Entrance | Street-level entrance and descent | 1 |
| Metro_Tunnels | Metro platform, abandoned tunnel and hallucination scenes | 3, 5 |
| OmniCorp | Office floors, archive, lobby and exterior security areas | 1–3, 7 |
| Basement | Project Ash main room and storage | 2, 6 |
| Basement_Arena | Survival combat arena and Marcus encounter | 6 |
| Maya_Safehouse | Maya's temporary safe flat | 4 |
| Hospital_Basement | Abandoned hospital, Cross rescue and Marcus boss encounter | 4 |
| Industrial_Sites | Power station, communications tower base and explosives warehouse | 5 |
| Tower_Ascent | OmniCorp service stairs, elevators and floor 20 checkpoint | 7 |
| Tower_Control_Room | Final confrontation, CCTV reveal, countdown and ending decision | 8 |
| Tower_Rooftop | Rooftop establishing shot and ending/cutscene staging | 8 |

The requested five names are represented as core families: Apartment, OmniCorp, Basement, City_Streets and Tower_Rooftop/Tower_Ascent/Tower_Control_Room.

## 2. Layer stack

Use this order from bottom to top in world layouts:

1. `Ground` — ground tilemap, parallax 100,100.
2. `Road_Markings` — road markings and sidewalks, parallax 100,100.
3. `Buildings_Back` — rear building silhouettes and back walls, parallax 100,100.
4. `World_Props_Back` — props behind the player, parallax 100,100.
5. `World_Actors` — player, NPCs and enemies, parallax 100,100.
6. `World_Props_Front` — foreground props sorted/occluding player, parallax 100,100.
7. `Buildings_Front` — foreground wall/roof occluders, parallax 100,100.
8. `World_FX` — smoke, apparition, debris and world-space effects, parallax 100,100.
9. `Lighting_Overlay` — optional pixel overlays; do not use smooth gradients.
10. `HUD` — minimap, chapter/day, insomnia, health, stamina and evidence; parallax 0,0.
11. `Touch_Controls` — joystick and buttons; parallax 0,0.
12. `Dialogue_UI` — dialogue box, portrait, choices and typewriter text; parallax 0,0.
13. `Pause_UI` — pause/settings overlay; parallax 0,0.

For interiors, hide exterior-only layers and use the same layer names where possible so common event sheets remain reusable.

## 3. Global object types

| Object type | Construct 3 type | Required instance variables / data |
|---|---|---|
| Player | Sprite | Health, Stamina, Facing, IsMoving, IsAttacking, IsDodging, IsHidden |
| NPC | Sprite | CharacterID, DialogueID, Faction, IsHostile, CanSeePlayer |
| Enemy | Sprite | EnemyType, Health, State, PatrolRouteID, AlertLevel |
| KaiApparition | Sprite | ApparitionType, TriggerInsomnia, IsVisibleToOthers |
| WorldProp | Sprite | PropID, Interactable, InteractionID, OcclusionY |
| Door | Sprite | DoorID, TargetLayout, TargetX, TargetY, Locked, RequiredQuest |
| Evidence | Sprite | EvidenceID, ClueValue, Collected, RequiredFlag |
| SecurityCamera | Sprite | CameraID, Active, Rotation, DetectionRange, Alerted |
| SearchZone | Sprite/shape | ZoneID, Active, DetectionMode |
| DialogueController | global object logic | CurrentDialogueID, CurrentLine, IsTyping, ChoiceState |
| QuestController | global object logic | ActiveQuestID, ActiveObjectiveID, QuestState |
| IsometricTilemap | Tilemap | Tile set and collision polygons |
| HUDController | global object logic | Bound to global variables |
| TouchJoystick | Sprite/Touch input | VectorX, VectorY, Active |
| InteractionTarget | invisible Sprite | InteractionID, PromptType, Enabled |

Construct 3 object types do not all need to be placed in every layout. Use families for common behavior where practical.

## 4. Global data contract

Import `data/dialogue_and_quests.json` as the project's data source and keep it as the single source of truth for story data. Recommended Construct 3 implementation:

- Add a JSON object named `StoryData`.
- Import the JSON file through the JSON object's data/import workflow available in the current Construct 3 editor.
- Add a Dictionary named `RuntimeFlags` for mutable flags and a Dictionary named `CollectedEvidence`.
- Add global variables matching the `global_variables` section of the JSON.
- Do not edit the source JSON by hand inside event logic; use event actions to update runtime state and read story records by ID.
- Store the current chapter, quest and dialogue IDs separately. Never rely on array position as a permanent identifier.

The JSON file is valid JSON and is intended as structured source data. Construct 3 event sheets still need explicit logic to read its fields; importing a JSON object does not automatically create quest behavior.

## 5. Event sheet organization

Create these event sheets and include them in the layouts that need them:

| Event sheet | Responsibility |
|---|---|
| ES_Core | Initialization, global clamps, scene transitions, pause |
| ES_Player | 8-direction movement, animation, collision and Y sorting |
| ES_Touch | Virtual joystick and touch action buttons |
| ES_Insomnia | Insomnia bands, screen effects and hallucination spawn rules |
| ES_Dialogue | Dialogue lookup, typewriter, portraits and choices |
| ES_Quests | Quest/objective activation, completion and failure |
| ES_Investigation | Evidence collection, inspect prompts and clue counter |
| ES_Stealth | line of sight, cameras, enemy alert and Alerts counter |
| ES_Combat | melee, stamina, damage, dodge, boss phases |
| ES_Chapter01 | Apartment, clinic, fire, Kai tutorial |
| ES_Chapter02 | OmniCorp archive and financial district sabotage |
| ES_Chapter03 | blackout driving sequence and Vance interrogation |
| ES_Chapter04 | Maya safehouse, hospital infiltration, Marcus boss |
| ES_Chapter05 | Zero Day sites and device disarming |
| ES_Chapter06 | basement waves and escape |
| ES_Chapter07 | tower ascent and Vance confrontation |
| ES_Chapter08 | final Kai fight, CCTV reveal, ending evaluation |

## 6. Chapter-to-layout routing

| Chapter | Sequence |
|---|---|
| 01 | Apartment → City_Streets → Metro_Entrance → OmniCorp → City_Streets → Basement_Arena |
| 02 | Basement → OmniCorp → City_Streets → Industrial_Sites/Central_Bank |
| 03 | OmniCorp → City_Streets → Metro_Tunnels → Police_Interview |
| 04 | Maya_Safehouse → City_Streets → Hospital_Basement → Sewer_Tunnels |
| 05 | Metro_Tunnels → City_Streets → Power_Station → Communications_Tower → Explosives_Warehouse |
| 06 | Basement → Basement_Arena → Basement_Escape |
| 07 | City_Streets → Tower_Ascent → OmniCorp_Floor_20 → Tower_Control_Room |
| 08 | Tower_Control_Room → CCTV_Observation → Tower_Rooftop or ending cutscene |

## 7. Reusable layout requirements

Each layout must contain:
- A defined player spawn marker and exit/transition markers.
- Collision geometry independent of decorative sprites.
- A navigation/occlusion plan for walls and buildings.
- A layer for interactive props.
- A consistent camera target.
- A layout-entry event that reads CurrentChapter and ActiveQuestID.
- A reset/cleanup event for temporary enemies, apparition sprites and transient effects.

## 8. Data validation and story integrity

- Every quest ID and dialogue ID must be unique.
- Every dialogue speaker must map to a known character ID or Narrator.
- Choice effects must update only declared global variables or runtime flags.
- Numeric variables must be clamped to their declared ranges.
- Evidence collection must never exceed 25.
- The true ending requires more than 18 clues and Trust_Maya greater than 75, plus successful shutdown at the finale.
- The secret ending requires exactly 25 clues, zero alerts and a completed stealth-run flag.
- The tragic ending requires Influence_Kai greater than 80 and VancePersuaded false.
- Chapter 7's 12-minute / 10-minute discrepancy remains intentionally unresolved.
- If ending conditions overlap, current JSON priority is Secret → True → Tragic. Confirm this priority in playtesting before final release.

## 9. Import and smoke-test checklist

1. Add the JSON object and import `data/dialogue_and_quests.json`.
2. Add the five global numeric variables plus the additional flags declared in the JSON.
3. Create the shared layers with exact names and parallax settings.
4. Create the common object types and instance variables.
5. Open a test layout and confirm StoryData can be read.
6. Verify one dialogue node can be found by ID and its Arabic lines display correctly.
7. Verify one quest can activate, complete an objective and update its status.
8. Verify evidence increments once and clamps at 25.
9. Verify each ending condition evaluates as intended using temporary test values.
10. Only then begin the detailed chapter event sheets.

**Important:** This is the project architecture and data contract. It does not claim that the Construct 3 project has already been assembled or that the JSON import has been tested inside Construct 3 on the user's device.
