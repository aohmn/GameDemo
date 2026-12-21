# Characters and animation

## 5. Nhân vật & Animation (`"kind": "character"`)
- **Tỷ lệ vàng theo kích thước canvas** (theo lưới tỉ lệ **3 đầu / 4 đầu / 6 đầu** với mốc Vai–Eo–Hông–Gối–Đáy chân; luôn chừa lề ≥ 4px mỗi phía, chân chạm đúng `anchor.y`):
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
  - Khai báo `designSpec.hitbox`, `designSpec.hurtbox`, `designSpec.sockets` để khai báo dữ liệu khung va chạm trong asset pack.

