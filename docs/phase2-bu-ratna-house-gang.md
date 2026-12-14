# Phase 2 — Bu Ratna House & Gang Haji Somad

## Scope and baseline

This pass starts from the supplied `pengantar-malam-phase1-overhaul(1).zip` project. The current `GreyboxRatnaBuilder.gd` already contained the 8.2 × 8.2 m main house, a 2 × 4 m porch, the `PintuPivotBuRatna` delivery door, Bu Ratna's NPC, compound fence runs, four alley rental-house shells, roof panels, living-room furniture, puddles, alley lighting, overhead alley cables, and a clothesline. The phase therefore extends and refines those existing constructions rather than rebuilding them.

The following files were audited for dependencies and scope:

- `scripts/systems/GreyboxRatnaBuilder.gd`
- `scripts/systems/GreyboxLevelBuilder.gd`
- `scripts/systems/GreyboxLevel.gd`
- `scripts/systems/DeliveryDoor.gd`
- `scripts/systems/NeighborhoodBuilder.gd`
- `scripts/systems/NeighborhoodResidentialBuilder.gd`
- `scripts/systems/NeighborhoodRoadsideBuilder.gd`
- `scripts/systems/NeighborhoodGeometryFactory.gd`
- `tests/P1TestRunner.gd`

The shared neighborhood builders and geometry factory were audited but intentionally not changed: the requested refinements are local to the Bu Ratna compound and its four alley rental houses, and changing the shared road/residential generators would affect unrelated sections of the 720 m world and the existing neighborhood snapshot test.

## Implementation

### Main Bu Ratna house

- Added a visual-only electric meter, meter face, vertical conduit, and short horizontal conduit on the exterior side wall.
- Added a tea tray, teapot, handle, and two cups to the existing coffee-table arrangement.
- Preserved the 8.2 × 8.2 m floor and existing 2 × 4 m porch.
- Preserved the front opening, door pivot, delivery-door script, NPC location/group, name plaque, porch light, and existing compound fence/collision layout.

### Gang Haji Somad rental houses

Each of the four existing rental shells now receives additional visual-only detailing:

- Small porch canopy with support brackets.
- Concrete step and doormat.
- Paired potted plants placed to either side of the doorway, leaving the center approach clear.
- Curtain panels behind the existing glass and window grille.
- Wall lanterns and deliberately varied warm porch lighting (two houses receive restrained OmniLight3D accents; neighboring houses remain unlit).
- Electrical meter and conduit.
- Side-mounted air-conditioning condenser and grille details.
- Damp facade accents.
- Roof-edge gutters and downpipes.

The existing four house roots, positions, rotations, house numbers, footprint collision bodies, and roof structure remain unchanged.

### Alley paving

- Added narrow decorative paving joints.
- Added four segmented edge-drain sections and small grate details, positioned between the existing porch-step footprints.
- Existing paving access, puddles, shared alley light, overhead cable segments, and clothesline remain in place.
- All new paving details are `MeshInstance3D` visuals without collision.
- Damp facade accents are limited to the two outer corners of each rental-house facade, clear of the central door and window openings.

## Gameplay invariants preserved

- `PintuPivotBuRatna` and `PintuBuRatna` retain their node names, parent relationship, `DeliveryDoor` script, and `target_name = "Bu Ratna"`; their world transforms move with the set-back house.
- `NPC_BuRatna` remains in group `npc_bu_ratna` and retains its living-room offset relative to the house; its world position moves with the set-back house.
- The main house floor remains 8.2 × 8.2 m.
- The existing four compound fence collision bodies remain unchanged, including the open center entrance.
- `AksesBuRatna` keeps its collision behavior and road-side endpoint; its house-side span is extended for the set-back.
- The four rental houses keep their original positions and their single intended shell collider each.
- Mission progression, interaction IDs, delivery flow, save/load, cutscene, and ending scripts were not modified.
- No external models, textures, fonts, or audio assets were introduced.

## Test changes

`tests/P1TestRunner.gd` now includes a focused `_check_ratna_environment()` pass that checks:

- Main house footprint and floor collider.
- Delivery door pivot, script, recipient, and collider.
- Bu Ratna NPC position and lookup group.
- House plaque and porch lighting.
- The four intended fence collision bodies.
- The `AksesBuRatna` collision surface and its preserved road-side alignment.
- All four rental-house names, transforms, shell colliders, house-number labels, and selected visual-only details.
- The intentionally varied porch-light pattern.
- Both damp facade accents on every rental house are positioned away from the door/window openings and remain visual-only.
- Damp facade accents on both outer corners, away from the door and window openings.
- Gang light, overhead cable, clothesline, utility, tea-table, paving, and drain details.

## Verification status

| Check | Status | Evidence / limitation |
|---|---|---|
| Archive extraction | PASS | Phase 1 ZIP extracted successfully. |
| Static resource-path scan | PASS (with optional fallbacks) | 81 unique literal `res://` paths scanned; 76 exist. Five pre-existing optional candidate paths are guarded by `ResourceLoader.exists()` and use fallback geometry/material. All paths introduced or directly used by Phase 2 resolve. |
| Godot 4.7.2 import/parser | NOT TESTED | A Godot executable is not available in the current environment. |
| P1 automated runner after this change | NOT TESTED | Runner assertions were added but could not be executed without Godot. |
| Visual inspection in the running game | NOT TESTED | Requires an interactive Godot runtime. |
| Door open/close and NPC delivery sequence | NOT TESTED | Existing scripts and transforms were preserved; actual interaction still needs runtime playthrough. |
| Player/motor clearance through fence opening | NOT TESTED | Geometry is unchanged, but physical traversal requires runtime testing. |
| Performance impact | NOT TESTED | A small number of visual meshes and two unshadowed OmniLight3D nodes were added; profile again in Godot. |

Do not interpret the previous Phase 1 results (115 PASS / 8 FAIL) as results for this Phase 2 build. They predate these changes. Likewise, the eight known neighborhood snapshot failures reported by the earlier Phase 1 document have not been re-run or resolved here.

## Files changed

- `scripts/systems/GreyboxRatnaBuilder.gd`
- `tests/P1TestRunner.gd`
- `docs/phase2-bu-ratna-house-gang.md`
- `docs/P1-regression-checklist.md`
- `README.md`


## Placement correction — 14 December 2026

The user-provided in-game screenshot showed the main Bu Ratna house visually crowded between two neighboring rental houses. The main house and its compound were moved 4.5 m backward along local/world X (the house faces +X toward the main road). The existing flat node hierarchy and NodePaths were preserved by applying the same local offset to the top-level nodes created for the house. The four neighboring rental-house shells, gang entrance sign, and alley dressing remain at their original positions.

The road-side endpoint of `AksesBuRatna` remains fixed at X = -3.73 m. Its house-side endpoint now reaches X = -28.50 m, so its center and dimensions are updated to `Vector3(-16.115, -0.08, -180.0)` and `Vector3(24.77, 0.16, 7.0)`. The phone compass destination is updated to the new house-zone center at `Vector3(-34.5, 0.0, -180.0)`.

`PintuPivotBuRatna`, the delivery door, NPC group membership, house identity plaque, porch light, compound-fence collision, and all main-house geometry retain their original node names and hierarchy. Their positions receive the same setback offset. The alley contract houses are built after the offset pass and do not inherit it.

Static regression assertions were updated for the new hierarchy, house setback, unchanged neighbor placements, and access surface dimensions. Godot runtime, visual, and physical motorcycle validation must still be run in Godot 4.7.2 before marking the placement correction fully tested.
