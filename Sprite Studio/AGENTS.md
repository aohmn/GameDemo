# Vẽ sprite & asset game bằng JSON (`sprite-agent`) — Sprite Studio 3.0

Folder gồm 3 file:
- `AGENTS.md` (hướng dẫn chuẩn để AI vẽ đúng & đẹp)
- `Sprite-Studio-3_0.html` (**Sprite Studio 3.0** — tool nhập JSON, xem rig/pose với bóng mờ & hitbox, neo đầu xương `"@bone.tip"`, gộp/tách viền `outlineGroup`, vạch tỉ lệ người 3/4/6 đầu, đổi skin 1 chạm, tốc độ 0.25×–1.5×, lưới 16px·32px, lặp Tile 3×3, co giãn UI 9-slice, auto-trim, xuất PNG / Sprite Sheet / **Slots·Layers ZIP** / GIF động & chia sẻ về điện thoại)
- `sprite-check.mjs` (CLI kiểm tra cấu trúc, bộ xương `skeleton`, neo chân nhân vật, tương phản màu `ΔL*`, pixel rác 1–2px, khớp mép tile alpha+RGB, so sánh nhiều file & xuất trực tiếp ảnh PNG contact sheet `--png` + xem trước ASCII)

## Quy trình làm việc cho AI
1. Đọc 3 file này để nắm chuẩn JSON `sprite-agent`, bộ lệnh `/*RS*/.../*RE*/` và quy tắc kiểm tra.
2. Viết **MỘT** JSON `sprite-agent` hoàn chỉnh. Không chèn giải thích bên trong JSON.
3. Chạy kiểm tra:
   `node sprite-check.mjs <file.json> --ascii 1 --png`
   - `--png [out.png]` (tuỳ chọn `--cols N`, `--scale N` — tool tự giảm `--scale` hoặc gợi ý mức hợp lý nếu ảnh quá lớn/nhỏ): xuất bảng contact sheet PNG nền caro + vạch neo chân bằng chính renderer của tool để AI soi chi tiết mặt, mắt, cổ, tóc (đặc biệt với asset `96×96`–`256×256`).
   - `--all-skins`: xuất **tất cả** biến thể trong `skins` (kèm bản `default`) vào chung 1 contact sheet PNG (mỗi skin 1 hàng có nhãn tên) để soi ám màu & tương phản mọi skin cùng lúc chỉ trong 1 vòng kiểm tra.
   - So sánh đồng bộ nhiều file (ví dụ `idle` vs `walk` vs `fishing`): `node sprite-check.mjs idle.json walk.json --compare fishing.json --png`.
   - Thêm `--post` nếu muốn ép bật hậu kỳ mặc định; `--raw` để tắt hậu kỳ; `--skin <tên>` để test riêng 1 skin. (Mặc định CLI vẫn **tự động** kiểm tra `ΔL* >= 8` & thứ tự sáng tối của mọi `skins` và `designSpec.materials`.)
4. Đọc ảnh PNG / bản ASCII + cảnh báo: nếu có `LỖI` hoặc dáng/lề/neo chân/tương phản màu `ΔL*`/pixel rác/mép tile chưa đạt thì sửa JSON rồi chạy lại (tối đa 5 vòng).
5. Khi `OK, không có lỗi`: đưa nội dung JSON sạch cho người dùng để họ dán vào ô **Nhập JSON** trong **Sprite Studio 3.0** (`Sprite-Studio-3_0.html`) rồi bấm **Xuất Asset Pack (ZIP)** để lấy đủ bộ file chuẩn cho engine / Map Studio (các nút xuất lẻ nằm trong mục *Xuất lẻ*).

## Khung JSON chuẩn
```json
{
  "format": "sprite-agent",
  "style": "pixel-art",
  "width": 64,
  "height": 64,
  "name": "hero_knight",
  "fps": 8,
  "anchor": {"x": 32, "y": 58},
  "tileable": false,
  "palette": {
    "skin": "#f2bfa0",
    "eye": "#1b182b",
    "armor": "#5e7ea6",
    "armor2": "#3c5273",
    "hi": "#9bc2e8",
    "cape": "#c73848"
  },
  "skins": {
    "Crimson": {"armor": "#a63a3a", "armor2": "#692121", "hi": "#eb7565"}
  },
  "autoOutline": "#161224",
  "innerOutline": {"opacity": 0.8},
  "celShade": {"depth": 3, "strength": 0.9},
  "rimLight": {"color": "#bce8ff", "strength": 0.55},
  "shade": false,
  "groundShadow": true,
  "pixelPerfect": true,
  "designSpec": {
    "kind": "character",
    "proportions": "chibi-2.2",
    "lighting": {"direction": "top-left"},
    "hitbox": [20, 14, 24, 44],
    "hurtbox": [22, 16, 20, 42],
    "sockets": {"head": [32, 18], "hand": [44, 34]},
    "landmarks": {"head": [32, 18], "torso": [32, 34], "leftHand": [22, 36], "rightHand": [44, 34], "leftFoot": [28, 57], "rightFoot": [36, 57]}
  },
  "skeleton": {
    "torso": {"pivot": [32, 36], "z": 3, "commands": []},
    "head": {"parent": "torso", "pivot": [32, 26], "z": 5, "commands": []}
  },
  "defs": {},
  "frames": [
    {
      "clip": "idle",
      "pose": {"torso": {"translate": [0, 0]}, "head": {"rotate": 2}},
      "layers": []
    }
  ]
}
```
- `style`: `"pixel-art"` (nét sắc, giữ bảng màu gọn, không bán trong suốt trừ VFX) hoặc `"semi-hd"` (tô chuyển mịn `gradient: "smooth"`, nhiều sắc độ, `celShade`, layer blend ánh sáng/bóng).
- `width` / `height`: hỗ trợ linh hoạt từ `16, 32, 48` (tile/icon/pixel hero), `64, 96, 128` (UI/nhân vật HD/cây/VFX), đến `192, 256` (asset HD lớn).
- `tileable`: `true` nếu cần mọi lệnh vẽ tự động cuộn nối mép (wrap modulo canvas) cho tilemap liền mạch.
- `skins`: object các bộ biến thể bảng màu (`{"Crimson": {"armor": "..."}}`) để người dùng đổi màu trang phục/giáp chỉ bằng 1 chạm trong tool (tool cũng có sẵn 5 preset màu tự động bỏ qua token `skin`/`eye`/`out`).
- Hậu kỳ tách khối nhân vật & vật thể:
  - `autoOutline`: `"selective"` | `{"mode": "selective", "darken": 0.45, "hueShift": true, "color"?: "#1a1428", "byGroup"?: true}` | `true` | `"#161224"` — chế độ `"selective"` tự lấy màu pixel sát rìa làm sẫm & ngả lạnh (`hueShift`), cạnh đón sáng viền mảnh mềm hơn cạnh khuất bóng (rất hợp tóc, da, áo trắng, tay áo); màu trắng/xám/bạc độ bão hòa thấp sẽ tự giữ tông xám lạnh trung tính thay vì ngả cam. Có thể đặt `"autoOutline": false` hoặc `"hueShift": false` **riêng trên từng xương/layer** (ví dụ mũi kiếm, hào quang, hiệu ứng VFX). Các layer `"blend": "screen"` / `"add"` tự động **tắt `autoOutline`** và được loại khỏi mask bóng/ánh sáng (`shade`, `rimLight`, `groundShadow`) để quầng sáng bán trong suốt không bị viền đen. Bật `"byGroup": true` (hoặc `"groupOutline": true` / `"mode": "group"`) để vẽ viền tách riêng theo từng `outlineGroup` (`AutoOutline_<group>`). Dùng `"#hex"` để viền 1 màu phẳng, hoặc `false` cho `semi-hd`.
    - **Lưu ý khi bật `autoOutline.hueShift: true`**: tránh đặt điểm sáng/ellipse có `opacity < 1` sát ngay mép ngoài cùng của silhouette (nhất là trên kim loại trắng/bạc), vì pixel bán trong suốt làm méo sắc độ vùng viền hậu kỳ.
  - `innerOutline`: `true | "#hex" | {color?, opacity:0..1, skipParent?: true}` — tự động kẻ viền ranh giới 1px nơi các bộ phận/layer đè lên nhau. Đặt `skipParent: true` (hoặc `mergeParent: true` / `innerOutline: false` trên từng xương/layer) để **bỏ đường viền giáp ranh với xương cha**, hoặc gán cùng `"outlineGroup": "shirt"` cho vai/tay áo/thân để chúng tự liền thành một khối vải không bị vạch ngăn.
  - `celShade`: `true | {depth:2..6, strength:0..1.5}` — đổ bóng & highlight nhiều bậc mượt theo hướng `designSpec.lighting.direction` trên từng bộ phận (ưu việt hơn `shade` 1px cho asset ≥ 48px và `semi-hd`).
  - `rimLight`: `true | "#hex" | {color?, strength:0..1, side?:"front"|"back"}` — viền bắt sáng cạnh ngoài giúp nhân vật nổi bật trên mọi nền tối.
- `layer.blend`: `"normal" | "multiply" | "screen" | "add" | "overlay"`.
- Tọa độ tính theo pixel, gốc `(0,0)` góc trên-trái. Màu hỗ trợ `#RGB`, `#RRGGBB`, `#RRGGBBAA`, tên CSS, hoặc `"$token"` trong `palette`.
- Tùy chọn chung trên mọi lệnh vẽ: `opacity` (`0..1`), `strokeWidth` (`1..32`), `pixelPerfect` (`true`/`false`), `alphaLock` (`true`), `blend`, `mirror` (`true` hoặc `"y"`, kèm `axis`), `rotate` (góc độ), `flipX` (`true`), `pivot` (`[x,y]`, mặc định lấy tâm hình), `wrap` (`true`/`false` ghi đè theo lệnh).

## Hệ xương phân cấp (`skeleton` / `rig` & `pose`) — Khuyên dùng cho Nhân vật / Boss / Quái
Thay vì vẽ lại toàn bộ tọa độ cho từng frame (dễ bị lệch tỷ lệ tay chân), AI định nghĩa cấu trúc nhân vật **1 lần** trong `skeleton` (ở tư thế chuẩn), sau đó mỗi frame chỉ cần xoay/dịch chuyển từng khớp bằng `pose`:
- Mỗi xương trong `skeleton` gồm:
  - `parent?`: ID xương cha (ví dụ `head`, `armL`, `armR` có `"parent": "torso"`; `weapon` có `"parent": "armR"`). Khi `torso` nhún `translate:[0,2]` hoặc nghiêng `rotate:6`, toàn bộ đầu và tay tự động đi theo đúng khớp nối!
  - `pivot`: `[px, py]` tọa độ khớp xoay trên canvas gốc (ví dụ vai `[18,23]`, hông `[21,32]`, cổ `[24,21]`).
  - `z`: thứ tự đè lớp (ví dụ `cape: 0, legL: 1, legR: 2, torso: 3, armL: 4, head: 5, armR: 6`). Có thể ghi đè `z` trong từng frame nếu tay đi ra sau/trước lưng.
  - `slot?` / `outlineGroup?` / `mergeParent?` / `innerOutline?` / `autoOutline?` / `hueShift?`: gán `slot` (ví dụ `"base_body"`, `"hair"`, `"shirt"`, `"pants"`, `"weapon"`) để gom các xương/layer cùng món đồ khi bấm **Xuất Slots / Layers (ZIP)**; gán cùng `outlineGroup` (ví dụ `"shirt"`) cho thân + vai/tay áo để gộp liền khối vải; bật `mergeParent: true` / `innerOutline: false` để bỏ viền giáp xương cha; đặt `autoOutline: false` hoặc `hueShift: false` trên xương như `sword` / ánh sáng để tránh viền tối hoặc ám sắc không mong muốn.
  - `points?` (alias `sockets` / `anchors`): khai báo các điểm neo cục bộ trên xương ở tư thế gốc, ví dụ `"rod": {"parent": "armR", "pivot": [40, 28], "points": {"tip": [62, 12]}}`. Sau khi xoay/dịch/lật theo `pose`, mọi tọa độ được tự biến đổi và truy cập bằng `"@rod.tip"`, `"@rod.tip.x"`, `"@rod.tip.y"`, hoặc kèm độ lệch `"@rod.tip+2,-4"`.
  - `commands`: mảng lệnh vẽ chi tiết của bộ phận đó ở tư thế chuẩn (tối thiểu cách mép canvas ≥ 4px).
- Trong mỗi frame:
  - `pose`: `{"torso": {"translate": [0, 1]}, "legL": {"rotate": 22}, "legR": {"rotate": -22}, "cape": {"rotate": 8, "wavePhase": 1.57}, "rod": {"rotate": -18, "points": {"tip": [60, 10]}}}` (hỗ trợ `rotate`, `translate: [dx,dy]`, `scale`, `flipX`, `z`, `visible`, `opacity`, `points`, `wavePhase`, `waveAmp`, `waveFreq`, `wave: {amp, freq, phase}`, hoặc viết tắt `"legL": 22`).
    - Dùng `wavePhase` trong `pose` (hoặc đặt `autoWave: true` ngay trên lệnh `ribbon`) để áo choàng, tóc, khăn quàng bay mượt qua các frame mà **không cần lặp lại layer vẽ phụ**.
  - `rigCommands?`: lệnh vẽ bổ sung theo frame gắn trực tiếp vào ma trận biến đổi của xương (ví dụ vệt chém `arc` gắn vào `armR` khi ra đòn).
  - `layers?`: khai báo thêm `layers` độc lập (như dây câu, VFX, hạt sáng; hỗ trợ `autoOutline: false`, `hueShift: false`, `wavePhase`). Hỗ trợ `"parent": "rod"` (tự biến đổi theo ma trận xương cha), `"attach": "@rod.tip"` (dính gốc layer vào đầu xương sau biến đổi), và tham chiếu `"from": "@rod.tip"` / `"to": [...]` trong lệnh vẽ để dây câu/hiệu ứng luôn dính chặt vũ khí ở mọi góc xoay.
    - Ví dụ dây câu luôn dính đầu cần: `{"name": "line", "commands": [{"type": "line", "from": "@rod.tip", "to": ["@rod.tip.x", 56], "color": "#dce8f5"}]}`.

## Bộ lệnh vẽ hỗ trợ
- `rect` `{x, y, w, h, r?, rx?, ry?, bevel?:true|{light,dark,size}, fill?:false, outline?}` — hình chữ nhật hoặc bo góc UI kèm vát nổi 3D (`bevel`).
- `ellipse` `{cx, cy, rx, ry, fill?:false, outline?}` (hoặc `x, y, w, h, r`).
- `ring` / `arc` `{cx, cy, rx, ry, innerR?|innerRx?, innerRy?, thickness?, startAngle?, endAngle?, fill?:false, outline?}` — vành tròn, cung chém kiếm, vòng phép, thanh máu cong (góc tính theo độ, 0° hướng phải, quay theo chiều kim đồng hồ).
- `capsule` `{from, to, r1, r2, control1?, control2?, points?:[[x,y,r],...], outline?}` — thân cây thuôn, rễ cây, cành, tay/chân có khớp, đuôi.
- `ribbon` (alias `taper`) `{points:[[x,y,r],...], widths?, r1?, r2?, smooth?:true, wave?:{amp,freq,phase}, autoWave?:true, fill?:false, outline?}` — dải lụa, áo choàng, khăn quàng, lọn tóc, lưỡi kiếm, tia lửa/sừng thuôn nhọn dần đến `r=0` với nội suy Catmull-Rom mượt & sóng uốn `wave` (đặt `autoWave: true` để tự chạy theo `frameIndex`/`frameCount`, hoặc điều khiển trực tiếp từ `pose.<bone>.wavePhase` qua từng frame).
- `polygon` `{points:[[x,y],...], fill?:false, outline?}`
- `path` `{d:"M10 10 C 20 0 40 0 50 10 Z", outline?}` — hình tô kín cú pháp SVG (`M L H V C S Q T A Z`).
- `curve` `{from, control1, control2, to}` · `line` `{from, to}` · `pixel` `{x, y}`
- `scatter` `{x,y,w,h | cx,cy,rx,ry, count, seed, shape:"dot|plus|diamond|leaf|blade|circle", colors:["$hi","$mid"], sizeRange:[1,3], angleRange?:[minDeg,maxDeg], opacityRange?:[0.5,1], margin?:0, wrap?:true}` — rải lá cây, cỏ nghiêng ngẫu nhiên, bụi phép, tia lửa, sỏi đá tái lập theo `seed`.
- `noise` (alias `grain`) `{pattern:"speckle|wood|stone|water", x,y,w,h | cx,cy,rx,ry, scale?:3, density?:0.48, dir?:"horizontal|vertical", colors:["$c1","$c2"], seed?:1337, opacityRange?:[0.4,1], wrap?:true}` — sinh vân gỗ, vân đá, gợn nước hoặc nhiễu hữu cơ; tự nối mép hoàn hảo khi `tileable: true` hoặc `wrap: true`.
- `clip` `{mask:[...]|maskRef:"defs_name", commands:[...]}` — chỉ giữ pixel nằm trong mask.
- `group` `{id?, parent?, attach?, z?, visible?, commands:[...], translate:[dx,dy], rotate:độ, scale:n, pivot:[x,y], flipX:true}`
- `use` `{ref:"defs_name", id?, parent?, attach?, z?, visible?, translate, rotate, pivot, scale, flipX}` — `defs_name` có thể là mảng lệnh `[...]` hoặc object `{"pivot":[x,y], "commands":[...]}`.
  - `z`: số thứ tự xếp lớp trong cùng danh sách lệnh (số lớn vẽ sau/đè lên trước), giúp đảo tay từ sau lưng (`z:1`) ra trước ngực (`z:6`) theo từng frame.
  - `parent` / `attach`: neo khớp cha–con ngay trong lệnh `use`/`group`/hình (ví dụ `{"id":"torso",...}` rồi `{"type":"use","ref":"arm","parent":"torso","attach":{"parent":"torso","from":[32,24],"to":[34,24]},"rotate":-15}`) để vai–tay–cổ–cổ tay khớp liền mạch không bị hở khớp khi animation. Có thể đặt `"visible": false` kèm `"id"` để làm điểm neo xương vô hình.

## Chuyển sắc, Dither & Hiệu ứng bề mặt
Trên `rect`, `ellipse`, `ring`, `arc`, `capsule`, `ribbon`, `polygon`, `path`:
- **Pixel-art dither**: `"dither": "bayer4" | "bayer2" | "checker"`, `"color2": "$sh"`, `"ditherDir": "top-left"|"top-right"|"top"|"bottom"|"left"|"right"|"radial"|"radial-inv"`.
- **Chuyển sắc bậc pixel**: `"gradient": true, "steps": 3..6, "color2": "$sh", "gradientDir": "..."`.
- **Chuyển sắc mượt Semi-HD / VFX**: `"gradient": "smooth"` (hoặc `"smooth": true`) kèm `"stops": [[0, "#fff8d6ff"], [0.45, "#ff9933cc"], [1, "#ff330000"]]` — hỗ trợ đa điểm dừng có alpha để làm glow/khói/năng lượng mịn. Với `ring`/`arc`, `"gradientDir": "radial"` (`"radial-inv"`) tự chuyển sắc từ trong lòng nét ra biên nét, hỗ trợ `"sweep"`/`"angle"` (mặc định cho `arc` khi bỏ trống `gradientDir`) và `"center"` (sáng lõi nét, mờ 2 mép).

## Bí quyết vẽ chuẩn đẹp theo từng loại asset

### 1. Cây cối & Tán lá (`"kind": "tree"` hoặc `"foliage"`)
- **Dáng bất đối xứng tự nhiên**: không dùng 1 hình tròn đơn điệu; ghép thân chính + rễ bành bằng `capsule` (`points` thuôn dần), đặt gốc chạm `anchor`.
- **Tán lá nhiều tầng (3 lớp)**:
  1. Lớp bóng tán sau (`$leaf_dk`) bằng 3–5 `ellipse`/`path` xếp lệch cụm.
  2. Lớp tán chính (`$leaf_mid`) + `alphaLock` bóng râm góc dưới-phải.
  3. Lớp cụm lá & highlight đỉnh (`scatter` với `shape: "leaf"`, `seed` cố định, `cx/cy/rx/ry` ôm từng cụm tán, ưu tiên phần trên-trái đón sáng).
- Pixel art: `autoOutline: "#191324"`, `shade: false`, `groundShadow: true`. Semi-HD (`"style": "semi-hd"`): tắt `autoOutline` cứng hoặc dùng `celShade` + highlight `gradient: "smooth"`.

### 2. Giao diện UI Game (`"kind": "ui"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- **Khung/Nút/Thanh**: dùng `rect` có `r: 4..10`, `outline: "$border"`, `strokeWidth: 1..2`, và `bevel: {"light": "$hi", "dark": "$sh", "size": 1..2}` để tạo cạnh nổi 3D rõ nét; thêm highlight mảnh phía trên và bóng hắt bên trong.
- **9-slice**: khai báo `"designSpec": {"kind": "ui", "slice": [top, right, bottom, left]}` để dùng khung co giãn trong engine game và kiểm tra trực tiếp ở chế độ xem **Co giãn 9-slice (UI)** trong tool HTML.
- **Icon/Thanh máu/Huy hiệu**: dùng `ring`/`arc` cho thanh tròn/đồng hồ, `path` hoặc `ribbon` sắc nét cho biểu tượng kiếm/tim/khiên, xoay trực tiếp bằng `rotate`, căn mép theo bội số `16px`/`32px` khi cần ghép UI grid.

### 3. Hiệu ứng VFX (`"kind": "vfx"`)
- Đặt `"autoOutline": false`, `"shade": false`, `"groundShadow": false`, `"pixelPerfect": false`.
- Dùng nhiều frame (`fps: 12..16`) thể hiện rõ vòng đời: tụ lực -> bùng nổ/chém -> tàn dư tan biến.
- **Vệt chém / Vòng xung kích**: `arc`, `ring` hoặc `ribbon` thuôn nhọn với `startAngle` / `endAngle` trượt góc qua từng frame, kết hợp `"gradient": "smooth"` và `"stops"` RGBA tan dần về `#RRGGBB00`.
- **Phát sáng & Tia lửa**: tách layer ánh sáng riêng có `"blend": "add"` hoặc `"screen"`; rải tia sáng bằng `scatter` (`shape: "diamond"` hoặc `"plus"`, `angleRange`, `opacityRange: [0.3, 1]`).

### 4. Tilemap liền mạch (`"kind": "tile"` hoặc `"tilemap"`)
- Kích thước chuẩn `16×16`, `32×32`, `48×48`, hoặc `64×64`.
- Bắt buộc đặt `"tileable": true`, `"autoOutline": false`, `"shade": false`, `"groundShadow": false`.
- Phủ kín nền bằng `rect` toàn canvas (`x:0, y:0, w:W, h:H`, kết hợp `dither: "bayer4"`/`"bayer2"` hoặc `noise` `pattern: "speckle"|"stone"|"water"` để tạo bề mặt tự nhiên).
- Mọi chi tiết chạm hoặc gần mép (viên gạch, cỏ `scatter` `shape: "blade"`, sỏi `circle`, `noise`, rãnh nước `path`) tự động cuộn qua mép đối diện nhờ `"tileable": true`.
- Chạy `sprite-check` (kiểm tra cả alpha lẫn độ lệch màu RGB giữa 2 mép đối diện) phải không có cảnh báo `mép tile chưa khớp`, và kiểm tra lại trong HTML ở chế độ **Lặp Tile 3×3**.

### 5. Nhân vật & Animation (`"kind": "character"`)
- **Tỷ lệ vàng theo kích thước canvas** (trong HTML có sẵn lưới **Tỉ lệ người: 3 đầu / 4 đầu / 6 đầu** kèm vạch Vai–Eo–Hông–Gối–Đáy chân; luôn chừa lề ≥ 4px mỗi phía, chân chạm đúng `anchor.y`):
  - **Chibi / Pixel Hero (`48×48` hoặc `64×64`, ~3 đầu)**: Đầu chiếm 33–40% chiều cao (rộng hơn thân để dễ đọc mặt & mắt ở kích thước nhỏ), Thân 30%, Chân 30%.
  - **Action / Semi-HD (`96×96` hoặc `128×128`, ~4 đầu)**: Đầu 22–25%, Cổ/Vai/Thân 35–38%, Chân 36–40% (tách rõ đùi + cẳng + giày bằng `capsule` + `rect`).
  - **Tỉ lệ chuẩn (`128×128` hoặc `256×256`, 6 đầu)**: Đầu 15–17%, Cổ–Vai–Eo ~35%, Hông–Gối–Bàn chân ~48%.
- **Thứ tự `z` chuẩn** (góc nhìn 3/4 hoặc ngang):
  `0: áo choàng/đuôi/tóc sau (ribbon)` → `1: chân sau` → `2: chân trước` → `3: thân/giáp` → `4: tay sau/khiên` → `5: đầu/tóc mái/mũ` → `6: tay trước/vũ khí`.
- **Tách khối & Ánh sáng**:
  - **Độ tương phản màu (`ΔL* >= 8`)**: các cặp màu shadow / base / highlight (ví dụ `$skin` & `$skin_sh`, `$armor` & `$armor2`, `$dk`/`$md`/`$hi`) cần cách nhau rõ độ sáng (`ΔL* >= 8`) và đúng thứ tự tối → vừa → sáng để không bị xỉn/bệt khi thu nhỏ (`sprite-check` tự động kiểm tra cho cả palette mặc định lẫn mọi `skins`). Có thể khai báo `"designSpec": {"materials": [{"name": "armor", "shadow": "$armor2", "base": "$armor", "highlight": "$hi", "skins": {"Crimson": {"highlight": "#ff9e8f"}}}]}` để tham chiếu `$token` linh hoạt và ghi đè theo từng skin.
  - Đặt `innerOutline: true` (hoặc `{opacity: 0.78}`) để tự tách đường viền giao nhau giữa đầu–cổ, tay–thân, tóc–mặt.
  - Pixel art hoặc line-art sắc nét nên dùng `"autoOutline": {"mode": "selective", "darken": 0.45, "hueShift": true}` + `rimLight` nhẹ; Semi-HD không viền thì tắt `autoOutline` và bật `celShade: {depth: 4, strength: 0.95}` + `rimLight`.
- **Quy tắc Animation có lực (không cứng đơ)**:
  - **Idle (4 frame)**: thân nhún `translate:[0,0]` → `[0,1]` (2px ở 96px), tay đối xứng ngược pha nhẹ `±4°`, áo choàng/tóc dùng `pose.cape.wavePhase` hoặc `autoWave: true`.
  - **Walk / Run (4–6 frame)**: chân trái/phải đánh đối nghịch `±22°..±32°`, tay vung ngược chiều chân để giữ thăng bằng, thân nhấp nhô `-1..+1px` khi bước qua điểm giữa. **Giữ chân chạm đất đúng `anchor.y`** (trừ clip nhảy `jump`/`fly`), không để lệch chân khi nối `idle` ↔ `walk` ↔ `attack`.
  - **Attack / Slash (4–6 frame)**: Chuẩn bị (giơ tay lùi `rotate: -25°`, `torso: -6°`) → Bùng nổ (vung mạnh `rotate: +55°..+85°` kèm `rigCommands` vẽ vệt cung `arc` / `ribbon` phát sáng) → Thu hồi.
  - **Trộn nhiều clip (`idle` + `walk` + `attack`) chung 1 JSON** (dùng chung `skeleton` để tỷ lệ & `footY` khớp tuyệt đối):
    ```json
    "frames": [
      { "clip": "idle", "pose": { "torso": { "translate": [0, 0] }, "cape": { "wavePhase": 0 } } },
      { "clip": "idle", "pose": { "torso": { "translate": [0, 1] }, "cape": { "wavePhase": 1.6 } } },
      { "clip": "walk", "pose": { "legL": { "rotate": 24 }, "legR": { "rotate": -24 }, "armR": { "rotate": 18 } } },
      { "clip": "walk", "pose": { "legL": { "rotate": -24 }, "legR": { "rotate": 24 }, "armR": { "rotate": -18 } } },
      { "clip": "attack", "pose": { "torso": { "rotate": -6 }, "armR": { "rotate": -32 } } },
      { "clip": "attack", "pose": { "torso": { "rotate": 8 }, "armR": { "rotate": 68 } },
        "rigCommands": { "armR": [{ "type": "arc", "cx": 42, "cy": 30, "rx": 16, "ry": 14, "startAngle": -50, "endAngle": 60, "thickness": 3, "color": "#fff4cc" }] } }
    ]
    ```
  - Khai báo `designSpec.hitbox`, `designSpec.hurtbox`, `designSpec.sockets` để xem khung va chạm trực tiếp trong tool HTML.

### 6. Chuẩn Modular / Paper-doll (ghép đồ rời trong engine)
Khi cần tách nhân vật thành nhiều mảnh trang phục rời để thay đồ/vũ khí động trong game, gắn `"slot"` trên từng xương/layer và bấm nút **Xuất Slots / Layers (ZIP)** trong HTML để xuất hàng loạt từng file `<tên>_<slot>.png` **cùng kích thước canvas, cùng scale, số cột/hàng và anchor** (không auto-trim lệch từng mảnh) kèm file `<tên>_slots.json` ghi thứ tự `z`.
- **Thứ tự `z` chuẩn giữa các slot** (từ dưới lên trên):
  `0: cape / back_hair` → `1: base_body` (thân, đầu, tay, chân trần/mặc định) → `2: pants` → `3: boots` → `4: shirt` → `5: armor` → `6: hair` (tóc trước/mái) → `7: hat` → `8: weapon / shield` → `9: fx`.
- **Quy tắc bóng chân**: **chỉ bật `"groundShadow": true` ở `base_body`**; luôn đặt `"groundShadow": false` ở tất cả slot đồ rời (`hair`, `shirt`, `pants`, `weapon`, `hat`...) để không bị chồng bóng đậm khi ghép trong engine. (Khi xuất ZIP, `GroundShadow` tự động gộp vào slot `base_body` nếu có.)
- **Đồng bộ khung**: mọi slot dùng chung `width`, `height`, `anchor`, `frames` và thứ tự `clip` để thả thẳng vào engine xếp chồng đúng khớp ở mọi frame.

## Asset Pack (1 file ZIP cho engine / Map Studio)
Nút **Xuất Asset Pack (ZIP)** tạo `<name>_assetpack.zip` gồm: `<name>_sheet.png` (sprite sheet, lọc nearest), `<name>.asset.json` (định dạng `sprite-asset-pack`) và `<name>.source.json` (JSON nguồn để sửa lại). `asset.json` ghi: kích thước khung, scale, anchor/pivot (chân), `pixelsPerUnit`, kích thước thế giới, loại asset, tile liền mạch hay không, bóng vẽ sẵn, vùng chiếm chân, hướng nhìn, clip/animation, hitbox/hurtbox/sockets/landmarks.
Khai báo tuỳ chọn trong `designSpec` (hoặc gốc JSON với `ppu`): `ppu` (số pixel gốc = 1 đơn vị thế giới, mặc định **32**), `footprint` `[rộng, sâu]` theo pixel gốc (mặc định lấy bề rộng `hitbox`; tile lấy cả ô), `facing` (`"side"`, `"4-dir"`, `"none"`). Đặt `name` ở gốc JSON để đặt tên file gói.

## Landmarks & ngưỡng màu (Sprite Studio HTML và `sprite-check` dùng chung một chuẩn)
`designSpec.landmarks` là object `{"tên": [x, y]}` (pixel, nằm trong canvas, nên rơi trên hình thật, sai số ≤ 2px). Thiếu landmark thì cả CLI lẫn HTML đều cảnh báo. Bảng điểm bắt buộc theo `designSpec.kind`:
- `character`: `head, torso, leftHand, rightHand, leftFoot, rightFoot`
- `tree`: `trunkBase, trunkTop, crown` · `foliage`: `trunkBase, crown` · `rock`: `center, edge`
- `vfx`: `origin, extent` · `water`: `surface, depth` · `terrain`: `topLeft, topRight, base`
- `prop`: `center, top, bottom` · `animal`: `head, bodyCenter, tailBase`
- `shirt`/`clothing`: `neckline, leftShoulder, rightShoulder, hem` · `pants`: `waistband, leftLeg, rightLeg, leftCuff, rightCuff`
- `ui`, `tile`, `tilemap`: không cần landmark.

Ngưỡng số màu mỗi frame (bỏ qua với `style: "semi-hd"` và kind `vfx`/`water`/`lighting`): `character` ≤ 24, cần/dây câu ≤ 12, `ui` ≤ 40, loại khác ≤ 32.

Khi nhập JSON, Sprite Studio hiện bảng danh sách cảnh báo ngay dưới thanh trên cùng (chạm ô trạng thái để mở lại, chạm bảng để đóng).

## Kiểm tra chất lượng trước khi bàn giao
- **Nhân vật/Cây/Prop**: chừa lề ≥ 4px (trừ UI/Tile), không có pixel rác 1–2px cô lập ngoài rìa, cặp màu shadow/base/highlight lệch sáng rõ (`ΔL* >= 8`), khớp nối không đứt, không bị trượt chân khỏi `anchor.y` hay lệch giữa các file, `pixel-art` giữ bảng màu gọn.
- **Modular / Paper-doll**: đúng thứ tự `z` giữa các slot, chỉ `base_body` có `groundShadow: true`, các layer `blend: "screen" | "add"` không bị viền đen.
- **Tilemap**: `tileable: true`, phủ 100% canvas, không đường nối gãy khi lặp 3×3.
- **Luôn đóng đủ ngoặc JSON** và không để dư dấu phẩy cuối mảng/object.

## Xuất thẳng cho Godot 4 (Gamedemo HD-2D)
- **Headless CLI (không cần mở trình duyệt)**:
  - Xuất trọn gói Asset Pack + Godot 4 `SpriteFrames` (`.tres`) + sheet trong suốt:
    `node sprite-check.mjs <file.json> --export-pack <thư-mục-assets> [--cols N] [--scale N] [--pad 1]`
    Tạo ra: `<name>_sheet.png`, `<name>.asset.json`, `<name>.tres`, `<name>.source.json`, và `<name>_assetpack.zip`.
  - Xuất từng frame PNG trong suốt rời (không nhãn, không nền caro — thay thế hoàn toàn script cắt frame thủ công):
    `node sprite-check.mjs <file.json> --export-frames <thư-mục-đích> [--scale N]`
- **Đệm ô / Edge-extrude (`--pad 1` hoặc ô *Đệm ô / Extrude* trong HTML)**: chèn viền đệm 1px và copy pixel mép ra rìa ô để chống lem viền khi camera orthographic 3D (GL Compatibility) di chuyển trên mobile. Mặc định `0` để khớp lưới cố định (`player_farmer`, `hub_icons`).
- **Tốc độ riêng theo clip (`clipFps`)**: khai báo `"clipFps": {"idle": 1.6, "walk": 8, "fishing": 3}` ở gốc JSON (hoặc `fps` riêng trên từng frame). `asset.json` và `.tres` tự lấy đúng tốc độ cho từng animation.
- **Nhận diện cả hướng rút gọn & đầy đủ**: hỗ trợ cả `_s / _e / _n / _w` lẫn `_south / _east / _north / _west`.
- **Gợi ý Godot 4 (`AnimatedSprite3D`)**: đầu file `<name>.tres` và trường `godot` trong `<name>.asset.json` ghi sẵn `pixel_size = 1/(ppu × scale)` (scale = hệ số phóng của sheet khi xuất) và `offset = Vector2(frameW/2 - anchorX, anchorY - frameH/2)`, kèm `texture_filter = NEAREST`.
