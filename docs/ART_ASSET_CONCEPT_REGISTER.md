# INSOMNIA — Art Asset Concept Register

This register records the first generated visual direction studies. They are **concept PNGs**, not yet engine-ready sprite sheets, transparent production sprites, tilemaps, or imported Godot resources. Keep the four-color palette and crisp pixel-art treatment when rebuilding production assets.

## Environment studies

- [Apartment — Alex's room](https://nebulacafe.studio/api/image/cmxm02vs80009jz07cnsx100v?i=0)
- [New-Veron street](https://nebulacafe.studio/api/image/cmxm034za000bjz07mffgheyz?i=0)
- [Metro entrance](https://nebulacafe.studio/api/image/cmxm03c6t000djz07rgj3x4ed?i=0)
- [OmniCorp exterior](https://nebulacafe.studio/api/image/cmxm03j9y000fjz07pu9l5s1e?i=0)

## Character studies

- [Alex Mercer](https://nebulacafe.studio/api/image/cmxm05lq2000njz07whq2nbwi?i=0)
- [Kai](https://nebulacafe.studio/api/image/cmxm05sf9000pjz07ox8d1fju?i=0)
- [Maya Lin](https://nebulacafe.studio/api/image/cmxm06014000rjz07j0t1uw8n?i=0)
- [Detective Arthur Vance](https://nebulacafe.studio/api/image/cmxm067pu000tjz072z8m4nah?i=0)

## VFX studies

- [Mirror apparition glitch](https://nebulacafe.studio/api/image/cmxm08xuz000vjz07fo5ad33n?i=0)
- [Rain and dust particles](https://nebulacafe.studio/api/image/cmxm095id000xjz0746vd6h2a?i=0)
- [Stealth detection distortion](https://nebulacafe.studio/api/image/cmxm09b4p000zjz07twf6m6uy?i=0)
- [Close-range interaction brackets](https://nebulacafe.studio/api/image/cmxm09ghh0011jz07sfe7pumm?i=0)

## Production conversion rules

- Master palette: `#94B0B7`, `#4A707A`, `#1C3144`, `#0B131E`.
- Native logical canvas: 640×360; integer scaling and nearest-neighbor sampling.
- Character target frame: 32×48 px, feet anchored at bottom-center.
- Ground tile target: 64×32 px diamond.
- Separate world art, collision, foreground occluders, and VFX. Never bake gameplay prompts into environment art.
- Each final asset must be checked for palette compliance, transparency, pivot, frame dimensions, and in-engine readability before being marked production-ready.

## Shared in-engine visual treatment

A shared Godot treatment, `game/godot/scripts/noir_world_treatment.gd`, is now installed by all 21 chapter scripts. It adds a restrained 64×32 oblique floor-seam pass, sparse drifting dust pixels, and small architectural edge ticks using only the canonical four-colour palette. Chapter roots also use Y-sort for depth ordering.

This is a first in-engine style pass, not a substitute for final authored production art. Character sprite sheets, unique chapter environment tiles, foreground occluders, and bespoke cinematic illustrations remain separate production tasks and must be validated in-game before being marked complete.

## Current integration status

The Chapter 01 apartment and street currently use procedural Godot pixel geometry and code-drawn atmosphere. These concept images are visual references only; they have not been imported as final textures. No Godot runtime validation or Windows export has been completed yet.


## Godot 4.8 visual overhaul

The generated atlas at `game/godot/assets/iso/iso_asset_atlas.svg` now provides transparent isometric floor, road, sidewalk, building, lamp, bin, car, door, window and furniture source art. Chapter 01 apartment and street draw their ground planes and primary props using 2:1 diamond geometry. The shared palette shader is applied on CanvasLayer 100 in chapter scenes.
