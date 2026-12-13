# Module 12 — OmniCorp Records Infiltration Prototype

## Scope
A separate playable HTML5 stealth slice for Chapter 02, following the basement investigation. It is a prototype scene, not a complete mission and not a Construct 3 project.

## Implemented
- Windows/browser keyboard movement (WASD / arrows), E / Space interaction.
- Touch joystick and interaction control; experimental Gamepad left-stick / south-button support.
- A compact fictional records-floor layout with static partitions and three cover zones.
- One patrol guard with a directional field of view, distance limit, and simple wall occlusion.
- Suspicion rises while the player is visible and outside cover; it decays when the player is not visible.
- On detection, an alert is counted and Alex is returned to the corridor checkpoint. This is recoverable; no softlock.
- A close-range document interaction (28 world units) retrieves the fictional water-quality incident record.
- Case File panel reports whether the record has been collected.

## Design constraints
- No real-world security bypass, facility sabotage, electrical infrastructure, or operational intrusion instructions.
- The level is a fictional abstract environment. Patrol logic is a game mechanic, not a model of real security systems.
- No objective markers or waypoint arrows. The document only receives the restrained proximity FX when Alex is very close.
- Cover is communicated through environment geometry, not floating labels in play.

## Known limitations
- Guard path is a simple horizontal patrol, not navigation/pathfinding.
- No sound propagation, multiple guards, animation system, combat, or final art assets.
- Case File is local to this slice and is not yet merged with the Chapter 01/02 save data.
- No browser/device/Construct 3 runtime test has been performed. Static source checks only.

## Verification
JavaScript syntax, HTML structure, required input handlers, patrol visibility, cover, suspicion recovery, alert checkpoint, document proximity interaction, and case-file state were statically checked before commit.
