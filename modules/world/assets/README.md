# World Asset Library

Reusable, self-contained Godot scenes/resources for map composition.

## Categories
- `buildings/`: houses, pavilions, gates, bridges, and architectural pieces.
- `vegetation/`: trees, bushes, grass, bamboo, and other plants.
- `water/`: ponds, lakes, streams, waterfalls, and reusable water surfaces.
- `terrain/`: ground tiles, terrain chunks, cliffs, and terrain transitions.
- `rocks/`: standalone rocks, boulders, and rock formations.
- `props/`: reusable decorative and functional map props.

## Contract
- Each placed asset is an independent reusable scene/resource with a stable ID.
- Assets own their geometry, local hierarchy, pivot, and asset-specific collision when gameplay requires it.
- Assets request materials through the World Shader Library by shader ID; they do not own or duplicate shader implementations.
- Assets must not reach into MapBuilder or another module. Expose only the minimal configuration needed by the map composition API.
- Prefer shared meshes/material resources and GPU instancing where appropriate; keep mobile rendering cost in mind.
- Do not add placeholder assets just to populate a category. Add a category README first, then real assets as separate tasks.
