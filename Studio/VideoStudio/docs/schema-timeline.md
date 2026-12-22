# Schema `*.video.json` (v2 — Gameplay & Bilingual)

## Top-level
```json
{
  "name": "stage_1",
  "lang": "en",
  "format": "16_9_360p_fast",
  "style": "pixel_showcase",
  "assets": { "hero": "presets/assets/hero_sample.ascii.json" },
  "audio": [{ "asset": "bgm", "at": 0, "gain": 0.45, "loop": true, "fadeIn": 0.4, "fadeOut": 1.0 }],
  "overlays": [{ "type": "progress", "y": 356, "h": 4 }],
  "shots": []
}
```
- `lang`: **`"en"`** (default) | `"vi"` | `"both"`. Overridable via `--lang`.
- Formats: `16_9_360p_fast` (640×360@15), `16_9_720p` (1280×720@24), `9_16_short` (1080×1920@30 TikTok/Reels), `1_1_square` (640×640@24), `pixel_4x` (480×270@12).

## Bilingual captions, text & VO
Any `caption`, `text` layer, or `vo` accepts a string OR `{ "en": "...", "vi": "..." }` (or `text_en` / `text_vi`):
```json
"captions": [{ "at": 0.2, "dur": 2.6, "en": "Critical hit!", "vi": "Đòn chí mạng!" }]
```

## Gameplay layers
- `parallax`: `{ speedX, scrollX?, asset?, bands?, farHillColor?, hillColor?, clouds?, seed? }`
- `tilemap`: `{ grid: ["GGGG", "DDDD", "SSSS"], tileSize, scale, y, scrollX?, tiles?: { "G": "grass_asset" } }`
- `sprite`: `{ id?, asset, x, y, anchor: "center"|"bottom", scale, flipX, shadow, flash, flashColor, clip, clipTimeline, fps }`
- `rig`: legacy `sprite-agent` `rig.json` + `atlas.png` (`{ asset, clip, clipTimeline, angle: "S"|"SE"|"E"|"NE"|"N"|"NW"|"W"|"SW", x, y, scale, shadow, flash }`) — VideoStudio vẫn render được loại asset cũ này; rig 3D mới dùng `Rig3D` (xuất `rig3d.json` + `atlas.png` + Godot pack), không dùng chung format `rig.json`
- `particles`: `{ preset: "dust"|"sparks"|"burst"|"rain"|"snow"|"petals", count, seed, x, y, burstAt?, dur?, speed?, colors?, world? }`
- `damage_text` / `floating_text`: `{ text, x, y, at, dur, scale, rise, color, crit?, world? }`
- `hud`: `{ label?, hp, maxHp, mp?, maxMp?, stage?, score?, x?, y?, w?, scale? }` (always screen-locked)

## Camera follow
```json
"camera": { "follow": "hero", "offsetX": 0, "offsetY": -30, "minX": 0, "maxX": 320, "zoom": 1, "shake": 0 }
```
Tracks any layer matching `"id"` while keeping `hud`, `captions`, and `overlays` pinned to screen space.

## Showcase / CLI layers
`rect` / `panel` · `progress` · `text` · `image` · `terminal` · `ascii_reveal` · `diff_split` · `lint_overlay`

## Multi-track audio (`audio[]` & `shot.sfx[]`)
`{ asset, at, gain, loop, trim, duration, fadeIn, fadeOut }` — mixed via `filter_complex` with `apad`/`atrim` (**never `-shortest`**).
