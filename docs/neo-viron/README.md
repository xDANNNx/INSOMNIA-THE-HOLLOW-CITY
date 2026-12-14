# Neo-Viron migration

The existing project remains in game/godot. Open project.godot in Godot 4.8 and press F5. Forward+ is the desktop default. For OpenGL use --rendering-method gl_compatibility. The rollback tag is checkpoint/pre-neoviron-8385aa9. No save conversion is required. The upstream lazy loading changes and the supplied Stage 14 candidate were merged without importing demo projects or publication scripts.

## Integration map

| Existing system | Runtime source and behavior |
| --- | --- |
| Title menu and 21 chapter scenes | Existing story controllers, quests, dialogue IDs and ending rules. 33 bounded isometric ground layers across eight chapters, including stage-specific surface switches. The original painted street uses a nonvisual material layer. |
| PlayerController, GuardAI, NoirArt | insomnia_cast/detail resources for eight actors. Eight standing directions. Other actions reuse front/rear clips and flipping. Not every NPC uses a full animation tree. |
| Interactable, FieldProp, CityEchoes | Neo-Viron props, journal and contact-based prompts. The lamp toggles. Coffee restores up to 35 stamina at a cost of five insomnia. Pills reduce insomnia by eight. The basement phone shows the C-4 missed call. Stair exits no longer grant unrelated evidence. |
| Investigation and relationships | Listening alone never increases clues. In the tower lobby Maya can verify one clue per discovered recording and award four trust per recording up to 24. Sending the file to Kai instead adds 15 influence. The choice is optional, exclusive and stored in puzzle flags. The ending thresholds have not changed. |
| Presentation | HUD pack icons, title skyline, portraits and fonts with the supplied OFL. Existing localized menus remain in place. The insomnia shader is below the dialogue and vitals layers. The default palette is now cold grey with preserved detailed source shading. |
| Sound and effects | Eight chapter tracks, eight ambience loops and 55 WAV effects. Material lookup through TileData. Spatial effects, combat, heartbeat, smoke, weather and guard awareness use existing event paths. Original voice manager retained. |
| Final chapter | NavigationAgent2D follows the player within the boss floor. Gallery stations are on the walkable surface. Final stills use different locations. Interact returns to the title from a finished or expired chapter. |

## Reproduction and evidence

Run `python tools/verify_release.py --godot PATH_TO_GODOT_4.8 --export` from the repository root. The gate uses isolated save and settings names. Only the export process uses the normal editor profile to locate the installed templates. Windows output requires INSOMNIA.exe and INSOMNIA.pck together.

[Campaign contact sheet](review.png) and [Arabic interaction](neo-ar.png). Spoilers in the following staged render checks: [gallery](memory.png), [hospital](awakening.png), [tower](city_of_ash.png), [station](new_phantom.png). These are real engine captures with selected states, not proof of a continuous playthrough.

Forward+ on the local GTX 1660 SUPER, 1920 x 1080 verified by readback, 20 warmup frames then 120 idle frames per scene, dummy audio. Average FPS was 103.0 in the apartment, 103.1 in the street, 103.3 at the pit entrance and 102.9 in the control room. The 95th percentile frame interval was 10.25 to 10.39 ms. These short samples do not establish a combat or loading performance guarantee.

## Missing assets and remaining QA

- No spoken recordings for the 42 active lines in Arabic and English (84 missing files). Keep subtitle fallback enabled.
- Independent eight-way walk, run and combat art, dedicated conversation, exhaustion and blackout poses, Henderson's full body, distinct staff, civilians and police variants remain incomplete.
- Some backgrounds are retained concept plates. Train and chase vehicles, some furniture and scene geometry still use the original drawing code. Separate connected corridors, train interiors, tower floors and the full requested location list are unfinished. Several chapter locations still share layouts.
- Not every prop is interactive or depth sorted. Full roof fading, elevation, navigation for all patrols, frame-by-frame audio synchronization, unified credits, every translated prompt and full cutscene production remain open.
- Tests cover staged branches and individual interactions. Play through the entire campaign from a fresh profile, check old saves at each transition and review all choices, accessibility settings, controller/touch input, alternate GPUs and long-session performance before a public release.
