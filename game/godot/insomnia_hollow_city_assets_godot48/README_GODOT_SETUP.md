# INSOMNIA: THE HOLLOW CITY — Godot 4.8 Asset Pack

## Folder Structure (Ready to drop into `res://`)
- `assets/sprites/tilesets/` -> Transparent isometric floor/wall tiles + full tileset atlas.
- `assets/sprites/props/` -> Transparent buildings, vehicles, streetlamps, furniture + full props atlas.
- `assets/sprites/characters/` -> Transparent detective poses + full NPC/Enemy sprite sheet atlas.
- `assets/sprites/items/` -> Transparent clues & items + interactive items/FX/cursors atlas.
- `assets/ui/` -> Separated UI/UX panels (HUD Watch, Dialogue Box, Investigation Journal, Inventory, Main Menu).
- `assets/world_levels/` -> Individual Level 1 to Level 12 isometric scene layouts.
- `assets/world_concepts/` -> Full 4-panel chapter overview sheets.
- `assets/master_sheets/` -> Full high-res master sheets (original + transparent background version).
- `shaders/pixel_noir_4color.gdshader` -> 4-Color Cold Blue-Grey Pixel Noir post-process shader for Godot 4.8.

## Godot 4.8 Setup Instructions
1. Extract this folder directly into your Godot 4.8 project root (`res://`).
2. Go to **Project > Project Settings > Rendering > Textures** and set **Default Texture Filter** to **Nearest** so all pixel edges remain crisp without blurring.
3. For Atlases (`atlas_*.png`), use `AtlasTexture` or `TileMapLayer` / `Sprite2D` Region Rect to slice individual frames.
4. To enforce the strict 4-color palette globally, add a `CanvasLayer` (Layer = 100) with a full-rect `ColorRect` and assign `shaders/pixel_noir_4color.gdshader` to its `ShaderMaterial`.
