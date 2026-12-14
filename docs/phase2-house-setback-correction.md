# Phase 2 Placement Correction — Bu Ratna House

Date: 14 December 2026

## User issue

The supplied in-game screenshot showed Rumah Bu Ratna too close to two neighboring rental houses on the left and right. The requested change was to move the main house farther back, without shifting the neighboring houses or breaking the delivery flow.

## Implementation

- Applied a local X setback of -4.5 m to all top-level nodes generated for the main house, compound, interior, NPC, and porch. The house still faces +X toward the main road.
- Preserved the existing flat node hierarchy and NodePaths; no reparenting or renaming was used.
- Kept the four `KontrakanGang*` neighboring houses and alley dressing at their original coordinates.
- Extended `AksesBuRatna` toward the house: world X range changes from [-24.00, -3.73] to [-28.50, -3.73]. Its road-side endpoint stays fixed.
- Updated the PhoneSystem compass target from X=-30.0 to X=-34.5.
- Updated P1 regression assertions for the new hierarchy and access geometry.

## Files changed

- `scripts/systems/GreyboxRatnaBuilder.gd`
- `scripts/systems/NeighborhoodBuilder.gd`
- `scripts/player/PhoneSystem.gd`
- `tests/P1TestRunner.gd`
- `docs/phase2-bu-ratna-house-gang.md`
- `docs/phase2-house-setback-correction.md`

## Preserved

- Main house footprint: 8.2 × 8.2 m.
- Existing node names and direct paths: preserved.
- Porch footprint: 2 × 4 m.
- `PintuPivotBuRatna` name and `DeliveryDoor` script.
- `NPC_BuRatna` group membership and relative living-room placement; its global transform moves with the house.
- House fence collider layout, neighbors, alley props, mission IDs, stage progression, checkpoint position, and road-arrival trigger.

## Geometric spacing estimate

The two closest side rental shells are `KontrakanGang03` and `KontrakanGang06`. Based on the existing roof and house-shell AABBs in the procedural builder, the closest X-direction roof clearance increases from approximately 1.18 m to approximately 5.68 m after the 4.5 m setback. This is a coordinate/bounds estimate, not a rendered measurement; confirm the perceived spacing in the running game.

The driveway keeps its road-side edge fixed at X=-3.73 m and extends its house-side edge from X=-24.00 m to X=-28.50 m. The new front edge meets the outer edge of the 2 m-deep porch.

## Validation status

- Source-level coordinate and hierarchy review: PASS.
- Static assertions updated: IMPLEMENTED, NOT EXECUTED.
- Godot parser/import: NOT TESTED.
- Automated P1 and save/load suites: NOT TESTED.
- Runtime screenshot / motor drive / NPC interaction: NOT TESTED.

The project must be opened and tested in Godot 4.7.2 before the change is considered runtime-verified.
