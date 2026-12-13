# Module 13 — Guard Awareness, Sound & Movement States

## Implemented in the OmniCorp HTML5 slice
- Three movement states: walk (WASD/arrows), sprint (hold Shift), crouch (hold Ctrl).
- Different movement speeds and periodic footstep noise radii for each state.
- A patrol guard can investigate a recent footstep position when it is within hearing range and has a clear line to that sound.
- Guard states: patrol, investigate, search, return.
- The guard moves toward the last heard position, searches briefly, then returns to the patrol route.
- Visual detection retains directional field-of-view and wall occlusion; suspicion rises faster while the guard is actively pursuing.
- On full detection, an alert is recorded and the player returns to a recoverable checkpoint.
- The existing close-range interaction FX and document pickup distance remain unchanged.

## Controls
- WASD / arrows: move.
- Shift: sprint (faster, loud).
- Ctrl: crouch (slower, quiet).
- E / Space: interact.
- I: open Case File.

## Boundaries and limitations
- This is abstract game AI for a fictional level, not a simulation or guide to real-world security systems.
- Sound is represented by periodic proximity events, not a physical acoustic simulation.
- One guard only; no coordinated search, camera network, combat, or dynamic navigation.
- Patrol/investigation movement is direct steering and can be blocked by some geometry; it is not production pathfinding.
- Case File and progress remain local to this isolated prototype; no cross-chapter save merge yet.
- No live browser, iPhone, Windows, Gamepad, or Construct 3 runtime test has been performed.

## Static verification
The updated script was parsed with V8 and checked for movement modes, footstep event generation, guard state transitions, visual occlusion, suspicion escalation/recovery, checkpoint recovery, and unchanged 28-unit pickup interaction.
