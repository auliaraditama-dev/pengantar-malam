# Phase 3 — Pos Ronda & Desa Sukamati Overhaul

## Scope

Visual refinement of the Pos Ronda and Desa Sukamati area while preserving the existing act 3 gameplay layout, interaction IDs, `GhostAtap` node, and neighborhood road landmarks.

## Implemented

### Pos ronda

- Converted the roof, table top, and village sign backing from collisionless `StaticBody3D` wrappers into direct `MeshInstance3D` visuals. Their names, positions, dimensions, and visible appearance are retained.
- Applied the existing weathered-wood texture to the four structural posts and roof cross beams.
- Added visual-only diagonal timber braces, a front gutter/downpipe, and a hanging lamp cord/shade.
- Added a low-poly tabletop radio with casing, front panel, tuner display, speaker slits, knobs, and antenna.
- Retained the existing platform, structural posts, sign interaction hitboxes, warning-board interaction, schedule board, clock, furniture, and props.

### Rumah warga kosong

- Added a front gutter, two downpipes, pipe clamps, and small corner weeds.
- Kept the original house root, shell dimensions, boarded door, boarded windows, inspection interaction, and roof silhouette.

### GhostAtap

- Preserved the `GhostAtap` node name, transform `(4.65, 3.86, -4.55)`, visibility, visual-layer setup, physics processing state, and builder reference.
- Added one low-energy, non-shadow `SpotLight3D` behind the roof to improve silhouette separation.

### Desa atmosphere

- Added seven small fallen-leaf meshes at the roadside edge; all are visual-only.
- Varied the four existing ground-mist emitters by density, lifetime, emission bounds, scale, and speed. The emitter count remains four and no new particle system was added.
- Kept the existing night ambience and radio audio ownership unchanged.

### Power infrastructure

- Corrected the cable-span limit for regular poles on the same side of the road. Their normal spacing is approximately 48 m, so the previous 36 m limit skipped normal spans.
- The new 52 m maximum allows regular 48 m spans.
- Every candidate span is sampled against the existing `_berada_di_area_khusus(z, side)` callback. Any span crossing a mission-clearance interval is still omitted.
- No new poles or OmniLights were added. Cable segments remain visual-only.

## Gameplay preservation

- `PanggungPosRonda` keeps its original solid collision.
- `PapanJalanInteract` keeps interaction ID `road_sign`, its hidden visual state, and separate collider.
- `InteraksiPapanPeringatanPosRonda` keeps interaction ID `inspect_warning_board`, its hidden visual state, and separate collider.
- `PintuRumahKosong` keeps interaction ID `inspect_empty_house` and its collider.
- `GhostAtap` story activation remains owned by `GreyboxLevel.gd`; the visual overhaul does not activate or animate it.
- Main road, village sign locations, road stop, and act 3 spawn were not moved.

## Tests added/updated

`tests/P1TestRunner.gd` now checks:

- Act 3 zone and builder references.
- Pos ronda platform collision.
- Roof/table/sign visuals have no collision wrapper.
- Sign and warning-board interaction IDs and callbacks.
- Radio, gutter, braces, house weathering, and weeds are visual-only.
- Abandoned-house inspection interaction and collider remain.
- `GhostAtap` transform, visibility, physics state, and node count remain unchanged.
- One non-shadow ghost backlight exists.
- The four fog emitters remain stable with deterministic density profiles.
- The neighborhood now contains 204 cable mesh segments, including new 48 m spans while preserving mission-clearance gaps.

Neighborhood snapshot expectations were increased by exactly 180 cable mesh segments (15 newly connected spans × 2 cable runs × 6 mesh segments). Expected totals are 993 direct children, 5,409 total nodes, and 4,639 `MeshInstance3D`; body and collision counts are unchanged.

## Validation status

- Source edits: IMPLEMENTED.
- ZIP/resource path consistency and static source review: pending final package checks.
- Godot 4.7.2 parser/import: NOT TESTED in this environment (Godot executable unavailable).
- P1 automated runner: NOT TESTED in this environment.
- Runtime visual inspection, player traversal, and manual interaction: NOT TESTED.

Do not mark the phase runtime-complete until the Godot import, P1 runner, and in-game act 3 checks have been run.
