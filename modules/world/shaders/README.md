# World Shader Library

Central library of reusable spatial shaders, grouped by material purpose.

## Groups
- `foliage/`: leaf, bush, grass, and bamboo foliage variants.
- `trunk/`: bark and wood variants.
- `ground/`: grass, dirt, mixed ground, and rocky soil variants.
- `water/`: pond, lake, stream, and waterfall variants.
- `wall/`: plaster, stone, brick, and timber wall variants.
- `roof/`: tile, thatch, and other roof variants.
- `rock/`: stone and cliff surface variants.

## Contract
- Every variant has its own descriptive filename and stable ID, e.g. `water/water_pond`.
- Asset scenes request a shader by ID through the library API. They do not preload shader files or construct/manage shader materials themselves.
- The library owns shader loading, shared ShaderMaterial resources, defaults, and per-instance parameter application.
- Prefer instance uniforms for per-instance tint/variation when supported; do not duplicate a ShaderMaterial for every placed object without a reason.
- Shader variants are procedural and texture-free unless a later task explicitly approves texture assets.
- Keep effects stylized and lightweight for Android. Avoid costly per-pixel loops and unnecessary texture reads.
- A new shader variant must document its intended asset group, exposed parameters, and mobile cost.
- Do not create placeholder shader files. Implement and validate each variant in a dedicated shader task.
