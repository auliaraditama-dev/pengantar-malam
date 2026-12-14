# Phase 4 — Old House Complete Renovation

## Scope

Renovation uses the Phase 3 project as its baseline. The work closes the open side gaps around the narrower rear kitchen corridor while preserving the front door, breakable kitchen door, backyard escape path, safe-zone trigger, mission progression, and existing landmark transforms.

## Geometry audit and result

The main house side walls are centered at `X = ±7.1`, `Z = 0.25`, with a `0.2 × 3.0 × 10.0 m` box. Their rear extent ends at `Z = -4.75`.

The kitchen corridor inner walls remain at `X = ±2.4`, centered at `Z = -7.6`, with dimensions `0.2 × 3.0 × 5.8 m`. The rear kitchen wall remains centered at `Z = -10.5`; the two outer wall sections keep the central `1.8 m` doorway opening, with side fillers and an upper lintel.

The new side connector walls are:

| Property | Left | Right |
|---|---:|---:|
| Center X | -7.1 m | +7.1 m |
| Center Y | 1.5 m | 1.5 m |
| Center Z | -7.575 m | -7.575 m |
| Dimensions | 0.4 × 3.0 × 5.85 m | 0.4 × 3.0 × 5.85 m |
| X bounds | -7.3 to -6.9 m | +6.9 to +7.3 m |
| Z bounds | -10.5 to -4.65 m | -10.5 to -4.65 m |

The connectors overlap the main side-wall span by `0.10 m` along Z and overlap the rear kitchen-wall span by `0.10 m` along Z and `0.10 m` along X. The side connectors, main walls, and rear wall therefore join with measurable overlap instead of merely touching at an edge.

The rear extension floor (`LantaiLorongDapur`) now spans `14.0 × 0.3 × 6.05 m` at `(0, -0.15, -7.7)`. Its Z range overlaps the main room floor by `0.075 m` to avoid a floor seam. The kitchen roof now spans `14.8 × 0.16 × 5.55 m` at `(0, 3.26, -8.3)`, covering the complete extension and both side connectors. Roof ribs were redistributed across the wider roof.

A low paved threshold (`PijakanKeluarDapurBelakang`) bridges the rear door sill to the first escape-path segment. The six escape segments, their fences, and `ZonaKeluarJalanUtama` remain in place.

## Visual work

- Continuous side-wall connectors use the existing weathered plaster material.
- Exterior reinforcement beams, moss patches, and concrete foundation trim were added as visual-only meshes.
- Rear kitchen roof, corrugated ribs, rafters, fascia, and gutters now cover the full extension width.
- The central kitchen passage and the existing rear door opening remain unobstructed.
- The new roof and trim are decorative `MeshInstance3D` nodes; the perimeter walls and walkable surfaces retain explicit collision bodies.

## Gameplay preservation

No edits were made to `GreyboxLevel.gd`, `PrologWorldController.gd`, `MissionManager`, `DeliveryDoor.gd`, cutscene logic, mission landmarks, or checkpoint coordinates.

Preserved identifiers include:

- `PivotPintuUtamaRumahTua`
- `InteraksiPintuUtamaRumahTua` / `open_old_front_door`
- `PintuDapurBelakang` / `break_door`
- `GerbangGeserRumahTua` / `open_old_gate`
- `MejaTengah` / `place_package`
- `ZonaKeluarJalanUtama`
- `JalanSetapakBelakang_0` through `_5`

`OLD_HOUSE_MODEL_SHELL_NAMES` was extended for the two new side-wall visual shells so future optional model replacement continues to hide matching placeholders without removing their collision.

## Automated regression additions

`tests/P1TestRunner.gd` now checks:

- Presence and active collision on both new connector walls and adjacent main/rear walls.
- Calculated overlap between the connector walls and adjacent walls.
- Rear roof dimensions and visual-only status.
- Rear floor footprint and `0.075 m` floor overlap, kitchen-door interaction ID/collider, rear threshold collider, six collidable escape segments, and road exit trigger collision.
- Four capsule-sized `CharacterBody3D.move_and_collide()` probes: left side, right side, rear-left corner, and rear-right corner.

These tests are implemented but have **not been executed** in this environment because a Godot executable is not installed. They must be run with Godot 4.7.2 before the renovation can be marked runtime-tested.

## Files changed

- `scripts/systems/GreyboxOldHouseBuilder.gd`
- `scripts/systems/GreyboxLevelBuilder.gd`
- `tests/P1TestRunner.gd`
- `README.md`
- `docs/phase4-old-house-renovation.md`

## Validation status

| Check | Status |
|---|---|
| Source and coordinate audit | PASS |
| Side/rear wall AABB overlap arithmetic | PASS |
| New resource-path check | PASS — no new required asset paths |
| Changed-file delimiter/structure check | PASS |
| ZIP integrity | PASS |
| Godot 4.7.2 parser/import | NOT TESTED — executable unavailable |
| P1 automated runner | NOT TESTED — executable unavailable |
| Actual player traversal at eight requested locations | NOT TESTED — requires interactive runtime |
| Front/side/rear/interior/top-down in-engine screenshots | NOT TESTED — requires editor/runtime |
| Full escape playthrough and AI traversal | NOT TESTED — requires interactive runtime |

## Remaining risks

- The new physical probes are test code and have not yet run in Godot. The optional `foto_keluarga_pudar.png` and `timber_framed_house_lod1.glb` paths are baseline soft references protected by `ResourceLoader.exists()`; they are not required for project startup.
- Lighting, roof silhouette, visual seams, AI navigation, and camera clipping need visual inspection in the editor.
- The exterior side-wall connectors create closed service-side pockets between the outer perimeter and the inner kitchen-corridor walls. They are intentionally inaccessible and enclosed; review their appearance in an in-engine cutaway or exterior camera before final art acceptance.
