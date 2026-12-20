# Khung JSON, Xương & Bộ lệnh vẽ (`sprite-agent`)

Đọc file này khi cần tra cứu cú pháp JSON `sprite-agent`, hậu kỳ tách khối, hệ xương `skeleton`/`pose`, danh sách lệnh vẽ hoặc hiệu ứng chuyển sắc/dither.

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
