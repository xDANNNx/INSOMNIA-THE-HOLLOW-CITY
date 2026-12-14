# Shared Isometric Environment Kit

All 21 chapter environments now share a procedural 2.5D dressing layer with theme-specific architecture and props.

- Godot 4.8, 640×360 reference resolution.
- 2:1 diamond floor grid and extruded building silhouettes.
- Scene themes: street, metro, office, apartment, clinic, underground, ruins, rooftop and surreal.
- Hard pixel edges; only `#0B131E`, `#1C3144`, `#4A707A`, `#94B0B7`.
- `environment_prop_atlas.svg` is the vector source sheet; `scripts/iso_world_kit.gd` supplies runtime dressing.

This is a cohesive procedural environment-art pass. Final bespoke character sprites, frame-by-frame animation, portraits, and bilingual recorded performances remain separate production tasks and must not be represented as complete.
