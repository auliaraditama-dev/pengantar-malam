# Visual critique follow-up

## Audit notes

- The eight world textures are all 256 × 256. The very small PNG byte sizes of `stone_pavers.png` and `terracotta_roof.png` do not by themselves prove a resolution or texel-density mismatch; the visible concern is that their tile patterns are much more regular and cleaner than the other weathered surfaces.
- `assets/models/` and `assets/textures/local_photos/` currently contain no production assets. The world is primarily assembled from procedural meshes.
- The prologue has one shared `WorldEnvironment` plus local lights. The main art-direction gap is that the global fog/ambient values stay nearly constant between zones, rather than a complete absence of local lighting.
- Existing roadside labels and signs already carry Indonesian text. Further exact wording should remain Label3D/code authored so it does not depend on generated lettering.

## Implemented in this follow-up

- `NeighborhoodGeometryFactory.gd` adds a low-resolution, seamless grime detail layer to existing paving and roof materials. It keeps the original source images and nearest filtering. If sibling files named `stone_pavers_weathered.png` or `terracotta_roof_weathered.png` are later added, the factory selects them automatically; otherwise it uses the current textures.
- `GreyboxLevelBuilder.gd` applies the same surface selection/detail to greybox materials, including the old-house and Bu Ratna surfaces.
- `NeighborhoodResidentialBuilder.gd` moves the procedural tree line beyond the house eaves and streetlight arm zone to reduce visual overlaps. Select façades receive low-poly alpha-cutout vine patches with no collision. A selected rental gets a legible `TAMU WAJIB LAPOR` sign placed above its porch light.
- `psx_foliage_cutout.gdshader` draws a small pixel-style vine silhouette using opaque cutout fragments; it does not use transparent blending or add physics bodies.
- `PrologWorldController.gd` now transitions ambient/fog color per mission zone, keeps fog density lower for road visibility, and gives one warehouse tube an occasional subdued flicker.
- `GreyboxRatnaBuilder.gd` adds a dim blue TV screen and local blue spill light. `GreyboxOldHouseBuilder.gd` lowers the porch light, adds a faint cool rim light, and prepares a family-photo frame and dated wall calendar.

## Pending bitmap assets

The requested CLI image-generation route is not run yet because `OPENAI_API_KEY` was absent during this edit. No key value is stored in the repository or included in logs. When the key is set locally, generate original seamless weathered paving and terracotta textures, plus a small faded family-photo image, as non-destructive sibling assets. Then inspect them, keep exact signage as Label3D, update `ASSET_CREDITS.md`, and confirm the factory selects the new textures.

## Validation and known limits

- `git diff --check`: PASS.
- Godot 4.7.2 parser/import, runtime lighting, collision regression, and screenshot review: NOT TESTED for this follow-up.
- No performance improvement is claimed. The weather detail adds a material feature to roof/paving surfaces, and some houses add two non-colliding cutout meshes. Profile the residential route before increasing their density.
- The tree line change is visual placement only; manually check that outer-map boundaries and residential silhouettes still read well.
- Mission landmarks, interaction IDs, door positions, and mission triggers were not intentionally changed.
