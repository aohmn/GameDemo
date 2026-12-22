# Phối hợp `SpriteStudio` → `VideoStudio` (`sprite-bridge.mjs`)

Khi làm video có sprite hoặc giới thiệu công cụ, **luôn dùng cả 2 tool theo đúng thứ tự**:

## 1. Tạo / kiểm asset bằng `SpriteStudio/`
Đầu vào `sprite-ai.mjs build` là JSON `format: "sprite-agent"` hoặc `source.json` / `atlas.json` legacy `pixel-art-studio`. Output của `Studio/Pixel CLI KIT/` (`pixel2d.json` + `.tres`) không đi qua `build` — Pixel2D đã xuất Godot 4 `.tres` riêng; ảnh `atlas.png` / `preview.png` của Pixel2D có thể nhúng vào VideoStudio dưới dạng PNG tĩnh hoặc spritesheet (`frameW`/`frameH`).
```sh
node SpriteStudio/sprite-ai.mjs build .sprite-work/hero.asset.json --out .video-work/hero_pack --scale 2
```
Với ASCII JSON (`*.ascii.json`): chỉ `review` được (và VideoStudio vẫn nhận trực tiếp làm asset — xem mục 2), **không** truyền vào `build`:
```sh
node SpriteStudio/sprite-ai.mjs review .sprite-work/hero.ascii.json --json
```
Giữ lại kết quả JSON thật (`issueCount`, `issues[]`, danh sách file xuất) để đưa vào layer `terminal` / `lint_overlay` trong video nếu làm video showcase.

## 2. Nhúng trực tiếp đầu ra vào `VideoStudio/`
1. **ASCII JSON (`*.ascii.json` hoặc JSON có `grid`/`frames[].grid`)**:
   ```json
   "assets": {
     "hero": "presets/assets/hero_sample.ascii.json"
   }
   ```
   Tự nhận `palette`, `autoOutline`, `pad`, `fps`, `clips`, và hỗ trợ layer `ascii_reveal`.

2. **Exported `*.asset.json` + `*_sheet.png`** (từ `sprite-ai.mjs build`):
   ```json
   "assets": {
     "hero_pack": "./hero_pack/hero.asset.json"
   }
   ```

3. **PNG Spritesheet**:
   ```json
   "assets": {
     "walk_sheet": { "src": "./walk.png", "frameW": 48, "frameH": 48, "fps": 8 }
   }
   ```

4. **PNG tĩnh** (contact sheet, icon, nền):
   ```json
   "assets": { "sheet": "./hero_pack/hero_sheet.png" }
   ```

## 3. Kiểm & xuất video bằng `VideoStudio/`
```sh
node VideoStudio/video-ai.mjs review .video-work/project.video.json --json
node VideoStudio/video-ai.mjs storyboard .video-work/project.video.json --out .video-work/board.png
node VideoStudio/video-ai.mjs build .video-work/project.video.json --out ./dist-video --format auto
```

Mẹo: Luôn để `"scale"` là **số nguyên** (`2`, `4`, `6`...) và `"nearest": true` để pixel art không bị mờ.
