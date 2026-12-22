/**
 * Pixel2D v2 — Godot 4 resource generators (.tres text format).
 * Produces SpriteFrames, TileSet, and StyleBoxTexture resources ready for drop-in use.
 * Pure portable ESM module (zero dependencies).
 */

/**
 * Generate a Godot 4 SpriteFrames .tres file for a sprite atlas.
 */
export function generateSpriteFramesTres({
  name = 'sprite',
  texturePath = 'res://assets/atlas.png',
  frameW = 16,
  frameH = 16,
  frameCount = 1,
  fps = 6,
  loop = true,
}) {
  const lines = [
    `[gd_resource type="SpriteFrames" load_steps=${frameCount + 2} format=3]`,
    '',
    `[ext_resource type="Texture2D" path="${texturePath}" id="1_tex"]`,
    '',
  ];
  for (let i = 0; i < frameCount; i++) {
    lines.push(`[sub_resource type="AtlasTexture" id="AtlasTexture_${i}"]`);
    lines.push(`atlas = ExtResource("1_tex")`);
    lines.push(`region = Rect2(${i * frameW}, 0, ${frameW}, ${frameH})`);
    lines.push('');
  }
  lines.push('[resource]');
  lines.push('animations = [{');
  lines.push('"frames": [');
  for (let i = 0; i < frameCount; i++) {
    const comma = i < frameCount - 1 ? ',' : '';
    lines.push(`{"duration": 1.0, "texture": SubResource("AtlasTexture_${i}")}${comma}`);
  }
  lines.push('],');
  lines.push(`"loop": ${loop ? 'true' : 'false'},`);
  lines.push(`"name": &"${name}",`);
  lines.push(`"speed": ${Number(fps).toFixed(1)}`);
  lines.push('}]');
  return lines.join('\n') + '\n';
}

/**
 * Generate a Godot 4 TileSet .tres file for a 16 or 47 autotile sheet.
 */
export function generateTileSetTres({
  texturePath = 'res://assets/atlas.png',
  tileSize = 16,
  cols = 4,
  rows = 4,
  surface = 'grass',
}) {
  const lines = [
    '[gd_resource type="TileSet" load_steps=3 format=3]',
    '',
    `[ext_resource type="Texture2D" path="${texturePath}" id="1_tiles"]`,
    '',
    '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_0"]',
    'texture = ExtResource("1_tiles")',
    `texture_region_size = Vector2i(${tileSize}, ${tileSize})`,
  ];
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      lines.push(`${c}:${r}/0 = 0`);
    }
  }
  lines.push('');
  lines.push('[resource]');
  lines.push(`tile_size = Vector2i(${tileSize}, ${tileSize})`);
  lines.push('terrain_set_0/mode = 0');
  lines.push(`terrain_set_0/terrain_0/name = "${surface}"`);
  lines.push('terrain_set_0/terrain_0/color = Color(0.32, 0.58, 0.36, 1)');
  lines.push('sources/0 = SubResource("TileSetAtlasSource_0")');
  return lines.join('\n') + '\n';
}

/**
 * Generate a Godot 4 StyleBoxTexture .tres for a beveled 9-slice panel.
 */
export function generateStyleBoxTres({
  texturePath = 'res://assets/ui_atlas.png',
  region = [2, 2, 28, 28],
  margin = 4,
}) {
  return [
    '[gd_resource type="StyleBoxTexture" load_steps=2 format=3]',
    '',
    `[ext_resource type="Texture2D" path="${texturePath}" id="1_ui"]`,
    '',
    '[resource]',
    'texture = ExtResource("1_ui")',
    `region_rect = Rect2(${region[0]}, ${region[1]}, ${region[2]}, ${region[3]})`,
    `texture_margin_left = ${margin}.0`,
    `texture_margin_top = ${margin}.0`,
    `texture_margin_right = ${margin}.0`,
    `texture_margin_bottom = ${margin}.0`,
    '',
  ].join('\n');
}
