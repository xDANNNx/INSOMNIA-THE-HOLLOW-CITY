# Proximity Interaction FX — Chapter 01 Prototype

## Player-facing behavior
- A small, restrained four-corner bracket effect appears around the nearest available interactable only when Alex is within **28 world units** of it.
- The effect pulses gently; it has no text, icon, waypoint, beam, map marker, or persistent highlight.
- The effect disappears immediately when Alex leaves the radius, when another interactable becomes nearer, or when the object is completed.
- The interaction action uses the same 28-unit radius. Pressing E / tapping the interaction control outside that radius does nothing.
- The FX is drawn in the scene canvas at the object's ground position, respecting the existing isometric projection and pixel-art rendering.

## Design constraints
- No proximity effect is rendered at medium or long distance.
- Only one target is indicated: the nearest valid object. This prevents visual clutter when several objects are nearby.
- Completed one-shot interactions are excluded.
- The effect uses the existing palette and a low-amplitude pulse; it does not add bloom, blur, anti-aliasing, or smooth gradients.
- No objective text or interaction prompt is introduced, preserving the discovery-first direction.

## Technical implementation
- `INTERACT_RADIUS = 28` is the shared threshold for visual feedback and interaction eligibility.
- `getNearbyInteractable()` resolves the nearest non-completed object inside the radius.
- `drawInteractFX()` draws four short corner brackets and a one-pixel center accent using the existing isometric transform.
- The function is called during the normal render pass and does not mutate gameplay state.

## Verification
- Static source checks should confirm the visual and interaction paths share the same radius and nearest-target resolver.
- JavaScript syntax validation is required after each change.
- No browser, iPhone Safari, Windows, or Construct 3 runtime test is claimed by this document.
