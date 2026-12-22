# Rig3D — Pure Node.js 3D Skeleton → 2.5D Pixel Art Rasterizer

- **0 npm dependencies**, pure Node.js built-ins (runs on Termux/Android and PC).
- Read `SKILL.md` for schema, anatomy rules, shared clips, and Godot/Studio integration.

## Commands
- List clips (token-saving): `node Rig3D/rig3d.mjs clips Rig3D/presets/fisherman_alabaster.rig3d.json --json`
- Render (8 dirs default, atlas `<= 4096×4096`, GIF only `S`/`E`): `node Rig3D/rig3d.mjs render Rig3D/presets/fisherman_alabaster.rig3d.json --out .sprite-work/fisherman_3d --size 64 --masks --godot --json`
- Selftest: `node Rig3D/rig3d.mjs selftest` (expect `SELFTEST OK 11/11`)

## Standard player character
- `presets/player_wasteland_clean.rig3d.json` is the standard player character for this workspace.
- When a task refers to the standard player character, use this preset as the source unless the user names another character or preset.
- Keep this preset's established character identity when making player variants; do not replace it with `wasteland_x64/` leftovers.

## Rules
- Directions match screen space: `S=0°`, `SE=315°`, `E=270°`, `NE=225°`, `N=180°`, `NW=135°`, `W=90°`, `SW=45°`.
- Unknown bone, material, shape `type`, clip, angle, or missing bones for shared clips exits with code `1` (never returns OK).
- 10 shared clips live in `Rig3D/lib/shared_clips.json` (`idle`, `walk`, `run`, `swing`, `hit`, `fall`, `pickup`, `sit`, `fishing_cast`, `fishing_reel`); presets override by name. Non-humanoid specs can pass `--no-shared-clips` or `"useSharedClips": false`.
- Never write rendered outputs inside `Rig3D/`; always output to `.sprite-work/` or a per-task temp folder `$TMPDIR/agent-<task>/` and delete it when done.
