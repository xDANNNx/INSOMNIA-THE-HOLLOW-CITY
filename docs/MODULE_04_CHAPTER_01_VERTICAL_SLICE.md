# Module 4 — Chapter 01 Playable Vertical Slice

## Delivered

A standalone browser prototype now exists at `prototype/chapter-01/index.html`.

It is a mechanics and pacing preview for the opening section, not a native Construct 3 project. It runs as a single HTML file without a build step and is designed for desktop keyboard and iPhone touch input.

### Implemented in the prototype
- 640×360 pixel canvas with nearest-neighbor rendering.
- Restricted four-colour blue-grey palette.
- Oblique/isometric-feeling room composition.
- Keyboard movement (WASD / arrows).
- On-screen touch joystick and interaction button.
- Interactable morning routine: sink, pills and wardrobe.
- Apartment exit → OmniCorp office → clinic.
- Henderson report conversation and the two canonical report choices.
- Maya clinic conversation.
- Kai's post-fire invitation conversation.
- Basement training interaction that reduces Insomnia to 35%.
- Insomnia HUD and objective text.

### Controls
- Desktop: WASD or arrow keys to move; E or Space to interact/advance dialogue.
- Touch: left virtual joystick to move; E button to interact/advance dialogue.
- The attack button is currently a placeholder and does not perform combat.

## Run it

1. Open the repository's `prototype/chapter-01/index.html` file.
2. To play it as a web page, publish the repository with GitHub Pages or download the file and open it in a modern browser.
3. On iPhone, open the published page in Safari and rotate to landscape for the intended 16:9 view.

GitHub source: https://github.com/xDANNNx/INSOMNIA-THE-HOLLOW-CITY/blob/main/prototype/chapter-01/index.html

## Known limitations — do not mistake this for a finished game

- The prototype is a standalone HTML5 preview, not a Construct 3 `.c3p` project.
- It uses simple geometric placeholder art, not the final generated sprite/tilemap assets.
- The current room transitions are simplified; the fire is represented by a dialogue transition rather than a full cinematic sequence.
- The report choice updates the displayed branch feedback but is not yet persisted to a save file or the main JSON runtime.
- Dialogue text is a compact preview, not the full final script.
- Combat, stealth, enemies, pathfinding, save/load, sound and later chapters are not implemented in this prototype.
- No browser/device QA has been performed on a physical iPhone in this session. Treat it as source-complete but not device-certified.

## Next implementation milestone

Port the validated vertical-slice flow into a native Construct 3 project:
1. Create the native project in Construct 3.
2. Add the real sprite and tilemap assets from Module 1.
3. Rebuild Apartment, OmniCorp and Clinic as native layouts.
4. Recreate the input, interaction, dialogue and quest systems from Module 3.
5. Open, preview and test the project in Construct 3 before calling it a playable C3 build.
