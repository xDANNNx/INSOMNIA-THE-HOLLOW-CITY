# Module 1 — Complete Asset & Sprite Production Catalogue
## INSOMNIA: THE HOLLOW CITY

**Art authority:** Creator-approved Master Isometric Art Prompt  
**Engine:** Construct 3 | **Reference viewport:** 640x360  
**Projection:** 2.5D oblique 3/4 isometric  
**Palette:** #D8E2DC, #9DB4C0, #5C6B73, #253237  
**Sampling:** Nearest-neighbor; crisp pixel edges; no anti-aliasing or smooth gradients.

> Dimensions below are source-pixel recommendations. Keep assets at native resolution and scale only by integer multiples. The story bible remains authoritative; asset names are production identifiers, not new story canon.

---

## A. Global production rules

1. Environment ground tiles use a 2:1 diamond convention. Recommended base tile: 64x32 px. Smaller 16x16 detail tiles are overlays, not replacements for the base grid.
2. Character frames use a consistent 32x48 px cell initially. Feet are anchored at bottom-center. If a generated character needs more room, use a larger cell consistently for every direction and animation.
3. Portraits are 48x48 px, framed separately by UI. Do not bake names or dialogue text into portrait images.
4. World objects use transparent PNGs. Tile sheets use exact cell grids with no gutters unless the sheet metadata explicitly defines them.
5. Use the same upper-left light direction and lower-right shadow direction across all assets. Dithering is sparse and material-specific.
6. Every prompt below inherits the master style. Append: “Use only #D8E2DC, #9DB4C0, #5C6B73, #253237; crisp pixel clusters; no text; no anti-aliasing; transparent background where applicable.”
7. For isometric assets, specify visible top and two side planes. For characters, specify an 8-direction view set with consistent scale and ground anchor.
8. A generated contact sheet is a visual reference, not automatically a production-ready spritesheet. Before import, crop and validate every frame at exact dimensions.

## B. Master prompt prefix

Use this exact prefix before each asset-specific prompt:

“Create detailed 2.5D isometric pixel art for INSOMNIA: THE HOLLOW CITY. Retro urban noir inspired by early isometric crime games and classic 16-bit pixel art. Oblique 3/4 isometric projection, consistent 2:1 ground-plane logic, dense abandoned urban architecture, detailed material pixel clusters, sharp dark outlines, intentional restrained dithering, cinematic psychological-thriller atmosphere. Strict desaturated blue-grey palette using only #D8E2DC, #9DB4C0, #5C6B73 and #253237 with controlled patterns derived from these colors. Crisp pixel edges, nearest-neighbor appearance, no anti-aliasing, no smooth gradients, no 3D rendering, no cartoon styling. Consistent upper-left lighting and lower-right cast shadows.”

## C. Environment tiles and tilemaps

| ID | Asset | Source size | Frames / variants | Prompt suffix |
|---|---|---:|---|---|
| ENV-001 | Interior concrete floor tilemap | 16x16 tile cells; sheet 256x256 | 8 variants | “Seamless worn apartment concrete and old linoleum floor tiles, cracks, scuffs, subtle stains; top-down ground plane.” |
| ENV-002 | Sidewalk tilemap | 64x32 base tile | 8 variants | “Isometric sidewalk diamond tiles, chipped curb edges, cracked slabs, drains and repair patches.” |
| ENV-003 | Asphalt road tilemap | 64x32 base tile | 8 variants | “Isometric diagonal asphalt road tiles, patched potholes, worn lane marks, oil stains without extra colors.” |
| ENV-004 | Crosswalk set | 64x32 module | 4 orientations | “Isometric worn pedestrian crossing stripes aligned to diagonal road grid.” |
| ENV-005 | Road junction set | 128x64 module | 4 rotations | “Four-way and T-junction isometric road modules, clean tile boundaries.” |
| ENV-006 | Curb and gutter set | 64x16 strip | 8 segments | “Raised curb, gutter channel, broken curb corner, drain inlet; modular edge pieces.” |
| ENV-007 | Alley ground set | 64x32 | 6 variants | “Narrow wet-looking but non-reflective alley paving, debris, cracks, manhole.” |
| ENV-008 | Metro platform tiles | 16x16 cells; 256x128 sheet | 8 variants | “Old metro platform floor, tactile edge represented with pixel pattern, tile seams.” |
| ENV-009 | Hospital basement floor | 16x16 cells; 256x128 sheet | 6 variants | “Abandoned hospital basement floor, chipped institutional tiles and stains.” |
| ENV-010 | Rooftop concrete tiles | 64x32 | 6 variants | “High-rise rooftop concrete panels, seams, vents and weather damage.” |
| ENV-011 | Sewer tunnel floor | 64x32 | 6 variants | “Isometric sewer walkway, shallow channel geometry indicated through pixel clusters.” |
| ENV-012 | Tower interior floor | 64x32 | 6 variants | “Corporate tower service-floor tiles, damaged carpet/concrete transition, modular.” |

## D. Buildings and architectural modules

| ID | Asset | Source size | Variants | Prompt suffix |
|---|---|---:|---:|---|
| BLD-001 | Brick facade modules | 64x64 | straight, corner, damaged | “Modular old brick building facade with two visible sides, windows and weathered masonry.” |
| BLD-002 | Apartment block C-4 | 192x224 | 1 landmark | “Dense aging residential tower C-4, repeated windows, damaged facade, rooftop silhouette; isometric 3/4.” |
| BLD-003 | Abandoned bar exterior | 160x128 | 1 | “Closed neighborhood bar with boarded windows, recessed entrance and worn sign panel with no readable text.” |
| BLD-004 | OmniCorp office facade | 192x256 | 1 landmark | “Cold corporate office exterior, repeated window grid, security entrance and forecourt.” |
| BLD-005 | Central OmniCorp tower | 256x384, split into modules | 1 landmark | “Tall corporate tower facade, modular floors, repeated windows, service ledges; split into reusable sections.” |
| BLD-006 | Old clinic exterior | 128x128 | 1 | “Closed night neurology clinic, shuttered entrance, police tape represented as palette pattern only.” |
| BLD-007 | Abandoned hospital basement walls | 64x96 | 6 modules | “Deteriorated hospital basement walls, pipes, service doors, exposed masonry.” |
| BLD-008 | Metro entrance structure | 128x128 | 1 | “Sunken subway entrance with stairs, railings, tiled landing and dark lower opening.” |
| BLD-009 | Power station exterior | 192x160 | 1 | “Industrial electrical substation, transformer housings, fences and warning panels without text.” |
| BLD-010 | Communications tower base | 128x192 | 1 | “Telecommunications tower base, service cabinets, antenna supports and fenced compound.” |
| BLD-011 | Explosives warehouse | 160x128 | 1 | “Industrial storage warehouse exterior, loading door, security lights and stacked crates.” |
| BLD-012 | Central bank exterior | 192x192 | 1 | “Monolithic central bank facade with broad steps, columns and blank emblem panel.” |
| BLD-013 | Rooftop structures | 64x64 modules | 8 | “Roof access shack, ventilation units, water tanks, antenna mounts and parapet modules.” |
| BLD-014 | Fire escape system | 64x96 module | 6 | “External metal fire escape stairs and landings, modular isometric side structure.” |

## E. Apartment interior props

| ID | Asset | Size | Variants / animation | Prompt suffix |
|---|---|---:|---|---|
| PROP-APT-001 | Bed | 48x32 | 1 | “Worn single bed, rumpled blanket, isometric furniture prop.” |
| PROP-APT-002 | Desk | 48x32 | 1 | “Small cluttered office desk with paper stacks and drawer.” |
| PROP-APT-003 | Chair | 24x32 | 1 | “Old chair, isometric furniture prop.” |
| PROP-APT-004 | Mirror | 32x48 | 1 + apparition overlay | “Tall narrow standing mirror with dark frame, front-facing plane aligned to isometric room.” |
| PROP-APT-005 | Sink | 32x32 | 1 | “Small bathroom sink and faucet, worn porcelain indicated in four-tone pixel art.” |
| PROP-APT-006 | Medicine bottle | 16x16 | 2 | “Small unlabelled medicine bottle and loose pills; no readable text.” |
| PROP-APT-007 | Alarm clock | 16x16 | 1 | “Old digital alarm clock with abstract unreadable display.” |
| PROP-APT-008 | Apartment door | 32x48 | closed/open | “Apartment entry door, lock and worn frame; separate open state.” |
| PROP-APT-009 | Window | 48x48 | intact/cracked | “Apartment window module with city silhouette outside.” |
| PROP-APT-010 | Cigarette and ashtray | 16x16 | 1 | “Tiny ashtray and cigarette, no smoke gradient.” |
| PROP-APT-011 | Photo frame | 16x24 | 1 | “Small family photograph frame; portrait details indistinct.” |
| PROP-APT-012 | Burnt apartment debris | 64x48 | 4 | “Charred furniture fragments and collapsed household debris after apartment fire.” |

## F. Street, urban and industrial props

| ID | Asset | Size | Variants | Prompt suffix |
|---|---|---:|---|---|
| PROP-URB-001 | Streetlamp | 24x64 | 2 | “Old city streetlamp with angular metal post and compact lamp head.” |
| PROP-URB-002 | Telephone pole | 24x80 | 2 | “Utility pole with crossarms and insulators, isometric.” |
| PROP-URB-003 | Overhead wire segments | 64x32 | 8 | “Thin pixel-art telephone/electric wire segments aligned to isometric diagonals.” |
| PROP-URB-004 | Utility transformer | 32x48 | 3 | “Street-side electrical transformer cabinet, weathered metal.” |
| PROP-URB-005 | Dumpster | 32x32 | 2 | “Large dented urban dumpster, lid open/closed.” |
| PROP-URB-006 | Trash bags | 16x16 | 4 | “Cluster of tied garbage bags, varied silhouettes.” |
| PROP-URB-007 | Manhole | 16x16 | 2 | “Circular manhole cover and open manhole state.” |
| PROP-URB-008 | Bench | 48x24 | 1 | “Old public bench, metal frame and worn slats.” |
| PROP-URB-009 | Bollards | 16x24 | 3 | “Short concrete and metal street bollards.” |
| PROP-URB-010 | Fence segments | 64x32 | 8 | “Chain-link and metal security fence modules with matching corner pieces.” |
| PROP-URB-011 | Police barricade | 48x24 | 2 | “Portable road barricade, no readable labels.” |
| PROP-URB-012 | Security camera | 16x16 | 2 | “Small wall-mounted surveillance camera, two facing directions.” |
| PROP-URB-013 | Posters and notices | 16x24 | 6 | “Torn paper notices with abstract illegible marks, no real words.” |
| PROP-URB-014 | Street debris | 16x16 | 12 | “Small grouped urban debris: cans, paper, broken masonry, bottle silhouettes.” |
| PROP-URB-015 | Electrical switch box | 24x32 | 3 | “Industrial power switch cabinet, closed and damaged states.” |
| PROP-URB-016 | Central bank ash emblem | 32x32 | 1 decal | “Simple abstract ash insignia stencil, monochrome pixel decal, no letters.” |

## G. Vehicles

| ID | Asset | Frame size | Frames | Prompt suffix |
|---|---|---:|---:|---|
| VEH-001 | Parked sedan | 64x32 | 4 directions | “Compact old sedan, isometric vehicle with visible roof and two side planes.” |
| VEH-002 | Police cruiser | 64x32 | 4 directions + 2 light states | “Unmarked-era city police car, monochrome lightbar; no real police insignia.” |
| VEH-003 | Delivery truck | 80x48 | 4 directions | “Boxy delivery truck, worn industrial vehicle.” |
| VEH-004 | City bus | 96x48 | 2 directions | “Old city bus with dark windows and simplified passenger silhouettes.” |
| VEH-005 | Moving van | 80x48 | 4 directions | “Plain moving van used in city street scene.” |
| VEH-006 | Vehicle damage overlay | 64x32 | 4 variants | “Cracked windshield, dented panel, broken headlight overlays matching sedan footprint.” |

## H. Characters and animation sheets

All character sheets use a consistent frame cell and bottom-center foot anchor. Recommended first-pass frame: 32x48 px. If this is too small for a character's silhouette, increase the whole cast consistently to 48x64 px rather than mixing scales.

| ID | Character | Required sheets | Frames |
|---|---|---|---|
| CHR-001 | Alex Mercer | idle, walk, run, interact, punch, block, dodge, hurt | idle 8 directions; walk 6x8; run 6x8; interact 2x8; punch 4x8; block 2x8; dodge 3x8; hurt 2x8 |
| CHR-002 | Kai | idle, walk, apparition, punch, dodge, hurt | idle 8 directions; walk 6x8; apparition 4x4; punch 4x8; dodge 3x8; hurt 2x8 |
| CHR-003 | Maya Lin | idle, walk, talk, use_camera, hurt | idle 8 directions; walk 6x8; talk 2x8; camera 3x8; hurt 2x8 |
| CHR-004 | Detective Arthur Vance | idle, walk, talk, aim, arrest | idle 8 directions; walk 6x8; talk 2x8; aim 2x8; arrest 3x8 |
| CHR-005 | Dr. Julian Cross | idle, talk, restrained | idle 4 directions; talk 2x4; restrained 2 |
| CHR-006 | Marcus | idle, walk, combat, attack, hurt | idle 8 directions; walk 6x8; combat 2x8; attack 4x8; hurt 2x8 |
| CHR-007 | Hollow civilian | idle, walk | idle 4 directions; walk 6x4 |
| CHR-008 | Hollow masked fighter | idle, walk, attack, hurt | idle 8 directions; walk 6x8; attack 4x8; hurt 2x8 |
| CHR-009 | Henderson | idle, talk | idle 4 directions; talk 2x4 |
| CHR-010 | Police officer | idle, walk, aim, search | idle 8 directions; walk 6x8; aim 2x8; search 3x8 |

**Character prompt template:** “Create a production-ready pixel-art sprite sheet for [CHARACTER], [frame cell] pixels per frame, exact grid [columns]x[rows], transparent background, consistent body proportions and bottom-center foot anchor. Show [animation] across [directions]. Isometric 3/4 view matching the project projection. No labels, no cell borders, no extra colors. Character silhouette and clothing must match the approved character description.”

Specific visual notes:
- Alex: tired office worker, loosened tie, pale shirt and dark trousers rendered only with the palette.
- Kai: long dark leather coat, round dark sunglasses, confident posture; never add a fifth color.
- Maya: practical investigative-journalist clothing, compact camera/bag props.
- Vance: older detective, authoritative coat silhouette.
- Cross: elderly neurologist, restrained posture when tied.
- Marcus: broad maintenance-worker silhouette, practical workwear.
- Hollows: ordinary civilian proportions with smooth featureless grey masks.

## I. Portraits

Portrait cell: 48x48 px, transparent or solid dark frame background. No text inside portrait.

| ID | Portrait | Size | States |
|---|---|---:|---|
| POR-001 | Alex | 48x48 | neutral, anxious, shocked, determined, exhausted |
| POR-002 | Kai | 48x48 | smirk, calm, angry, fractured |
| POR-003 | Maya | 48x48 | neutral, concerned, urgent |
| POR-004 | Vance | 48x48 | stern, suspicious, conflicted |
| POR-005 | Cross | 48x48 | calm, distressed |
| POR-006 | Marcus | 48x48 | neutral, threatening |
| POR-007 | Henderson | 48x48 | impatient |
| POR-008 | Hollow mask | 48x48 | blank mask, damaged mask |

Prompt suffix: “48x48 pixel portrait bust, centered face and shoulders, readable expression at native size, project four-color palette only, crisp pixel clusters, no text, no gradients.”

## J. UI and HUD

| ID | UI asset | Source size | Notes |
|---|---|---:|---|
| UI-001 | Dialogue frame | 320x88 | Nine-slice frame; dark panel and sharp pixel border |
| UI-002 | Portrait frame | 56x56 | Fits 48x48 portrait with 4 px inset |
| UI-003 | Choice panel | 240x72 | 2–3 choice rows; scalable |
| UI-004 | Insomnia meter frame | 120x12 | Fill handled by Construct 3 bar, not baked |
| UI-005 | Mini-map frame | 88x88 | Map content generated separately |
| UI-006 | Chapter/day label panel | 112x24 | Text rendered by engine |
| UI-007 | Interaction prompt | 32x24 | Icon-only E / touch prompt variants |
| UI-008 | Health bar frame | 72x8 | Dynamic fill |
| UI-009 | Stamina bar frame | 72x8 | Dynamic fill |
| UI-010 | Evidence counter icon | 16x16 | Document/magnifier symbol |
| UI-011 | Stealth alert icon | 16x16 | Eye/cone symbol |
| UI-012 | Touch joystick base | 96x96 | UI layer, parallax 0 |
| UI-013 | Touch joystick knob | 40x40 | UI layer, parallax 0 |
| UI-014 | Touch action buttons | 48x48 each | interact, attack, dodge |
| UI-015 | Pause/settings panel | 240x160 | Text and controls rendered separately |
| UI-016 | Inventory/evidence panel | 256x160 | Grid cells 32x32 |
| UI-017 | Ending title plate | 320x80 | Background plate only; title text rendered by engine |
| UI-018 | Loading/title logo plate | 320x120 | No embedded title lettering unless separately approved |

## K. Insomnia and narrative visual effects

| ID | Effect | Size | Frames / method | Prompt suffix |
|---|---|---:|---|---|
| FX-001 | Scanline overlay | 320x180 | 1 tileable overlay | “Sparse horizontal pixel scanline pattern, transparent.” |
| FX-002 | Noise tile | 64x64 | 4 variants | “Sparse monochrome pixel noise pattern, transparent; no gradients.” |
| FX-003 | Kai apparition silhouette | 48x64 | 4 frames | “Flickering fragmented silhouette of Kai, readable pixel clusters, transparent.” |
| FX-004 | Hollow face overlay | 32x32 | 4 frames | “Featureless mask impression emerging over civilian face, pixel overlay.” |
| FX-005 | Screen fracture overlay | 320x180 | 3 stages | “Pixel-crack overlay spreading from central mirror fracture, transparent.” |
| FX-006 | Impact burst | 32x32 | 4 frames | “Small monochrome melee impact burst, no bright colors.” |
| FX-007 | Dust/smoke puff | 32x32 | 4 frames | “Pixel dust puff and restrained smoke silhouette; no soft transparency gradient.” |
| FX-008 | Explosion debris | 64x64 | 6 frames | “Pixel debris burst in four-tone palette, readable discrete clusters.” |
| FX-009 | Search cone | 64x64 | runtime polygon | Construct 3 polygon/shape; no baked image required |
| FX-010 | Mirror reflection distortion | 64x96 | 4 frames | “Subtle broken reflection of Alex/Kai in mirror, exact four-tone palette.” |

## L. Chapter-specific asset coverage

| Chapter | Required environment groups | Characters / special props |
|---|---|---|
| 01 Cadence of the Dead | Apartment, C-4 exterior, street, metro entrance, OmniCorp office | Alex, Kai, Maya, Henderson, mirror, medicine, apartment fire debris |
| 02 The Seven Rules | Abandoned bar basement, OmniCorp archive, financial district, central bank | Alex, Kai, Marcus, Maya, Hollows, CD/data disc, power transformer, ash stencil |
| 03 Project Ash | City streets, freight metro tunnel, police interview area | Alex, Kai, Vance, police, police cruiser, stolen chemical container |
| 04 The Web of Lies | Maya safe flat, abandoned hospital basement, sewer access | Alex, Maya, Cross, Marcus, Hollows, restraints, medical file and receipt |
| 05 Hunting Ghosts | Curfew streets, power station, communications tower, explosives warehouse, metro | Alex, Maya, Kai hallucination, police, Hollows, bomb control panels |
| 06 Betrayal in the Pit | Basement arena, storage room, escape route | Alex, Marcus, Hollows, detonator-code case, arena props |
| 07 Ascending into Hell | OmniCorp lobby, service stairs, floors 1–40, floor 20 checkpoint | Alex, Maya, Vance, police, elevators, access panels |
| 08 The Mirror Fracture | Control room, camera monitor wall, rooftop | Alex, Kai, Vance, Maya, mirror, pistol prop, countdown console, CCTV monitors |

## M. Asset acceptance checklist

- [ ] Exact approved palette only.
- [ ] Consistent isometric projection and ground-plane orientation.
- [ ] Consistent upper-left lighting and lower-right shadows.
- [ ] Pixel edges are crisp; no anti-aliasing or smooth gradients.
- [ ] Exact frame dimensions and grid verified after cropping.
- [ ] Transparent backgrounds and pivots verified.
- [ ] Tile seams tested in a repeated grid.
- [ ] Character foot anchors remain stable through animation.
- [ ] Sprite sorting tested against a building/wall occluder in Construct 3.
- [ ] File name follows the prefix convention and is listed in the asset manifest.

**Production note:** This catalogue is the complete planned asset scope based on the eight chapters in the story bible. It is a specification, not a claim that all listed art files have already been generated.
