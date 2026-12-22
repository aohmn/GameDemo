---
name: rig3d
description: Bộ công cụ & Skill dựng asset 2.5D Pixel Art từ khung xương 3D FK (Player, Động vật 4 chân, Cá, Cây, Cỏ, Nước, Gió) bằng Node.js thuần (0 dependencies, chạy mượt trên điện thoại Termux/Android), tự động xuất /<tên_asset>/ gồm 8 hướng, mask, GIF, atlas <= 4096 và Godot 4.
---

# Rig3D Pro CLI Kit — Skill Vẽ & Sửa Lỗi Tối Ưu Token

## 1. Lệnh Chạy Chuẩn (Tiết Kiệm Token, Xuất Thẳng `/<ten_asset>/`)
```sh
# 1) Tự kiểm tra tool
node rig3d.mjs selftest

# 2) Xem danh sách clip có sẵn (không mở file json dài)
node rig3d.mjs clips presets/player_alabaster_dawn.rig3d.json --json

# 3) Ghép nhanh nhân vật/vật thể từ xương chuẩn + clip rời + file patch nhỏ
node assemble.mjs --rig rigs/humanoid.rig.json \
  --clips clips/humanoid/idle.json,clips/humanoid/walk.json,clips/humanoid/swing.json \
  --patch my_hero.patch.json --out my_hero.rig3d.json

# 4) Giải tự động góc cầm 2 tay cho vũ khí/cần câu (sai số < 0.05)
node rig3d-doctor.mjs solve-grip my_hero.rig3d.json --clip fishing_cast --bone rodBase --local 0,-0.1,-1.5 --write

# 5) Kiểm tra tỷ lệ, mất mắt, lệch tay cầm & 0 pixel chạm mép 8 hướng
node rig3d-doctor.mjs check my_hero.rig3d.json --json

# 6) Xuất đủ file vào thư mục ./<ten_asset>/ (atlas, preview_8dir, mask, GIF S/E, Godot .tres/.tscn)
node rig3d.mjs render my_hero.rig3d.json --masks --godot --json
```

> Lưu ý tiết kiệm token: **KHÔNG** viết lại toàn bộ file `.rig3d.json` 3.000 dòng từ đầu. Hãy chọn xương chuẩn trong `rigs/` + clip rời trong `clips/` rồi chỉ viết `*.patch.json` thay `materials` & `shapes` (hoặc `extraBones`), sau đó chạy `assemble.mjs`.

---

## 2. Bộ Xương Chuẩn (`rigs/`) & Clip Rời (`clips/`)

| Loại Asset | Xương chuẩn | Thư mục clip rời | Preset mẫu tham khảo |
|---|---|---|---|
| **Player / NPC** | `rigs/humanoid.rig.json` | `clips/humanoid/{idle,walk,run,swing,hit,fall,pickup,sit,fishing_cast_2h,fishing_reel_2h}.json` | `player_alabaster_dawn.rig3d.json`, `player_alabaster_dawn_fishing.rig3d.json` |
| **Động vật 4 chân** | `rigs/quadruped.rig.json` | `clips/quadruped/{idle,walk,run,pounce}.json` | `wolf_forest.rig3d.json` |
| **Cá / Thủy sinh** | `rigs/fish.rig.json` | `clips/fish/{idle,swim,bite,thrash}.json` | `fish_alabaster_dawn.rig3d.json` |
| **Cây cối** | `rigs/tree.rig.json` | `clips/flora/tree_{idle,breeze,storm}.json` | `oak_breeze.rig3d.json` |
| **Cỏ / Hoa** | `rigs/grass.rig.json` | `clips/flora/grass_{idle,sway}.json` | `grass_tuft.rig3d.json` |
| **Nước / Sóng** | `rigs/water_fx.rig.json` | `clips/fx/water_{idle,ripple,splash}.json` | `water_splash.rig3d.json` |
| **Gió / Lá bay** | `rigs/wind_fx.rig.json` | `clips/fx/wind_{idle,gust}.json` | `wind_gust.rig3d.json` |

*Quy tắc bắt buộc với asset không phải người*: đặt `"useSharedClips": false` và luôn giữ clip `"idle"` để xuất được `preview_8dir.png` và `autoplay` cho Godot.

---

## 3. Hệ Tọa Độ & Dấu Xoay FK 3D (Tránh Lỗi Xương Quay Ngược)
- `+Y`: lên trên | `+Z`: phía trước (`S`) | `-X`: bên PHẢI (`R`) | `+X`: bên TRÁI (`L`).
- Hướng camera 8 góc: `S=0, SE=315, E=270, NE=225, N=180, NW=135, W=90, SW=45`.
- **Cánh tay (`armR` / `armL` mặc định hướng xuống `[0, -1, 0]`)**:
  - `rotX < 0` (`-25° .. -135°`): **đưa tay VỀ TRƯỚC (`+Z`) rồi giơ LÊN TRÊN**.
  - `rotX > 0`: đưa tay ra sau (`-Z`).
  - `armR`: `rotZ > 0` kéo tay **VÀO TRONG** (về tâm ngực); `armL`: `rotZ < 0` kéo tay **VÀO TRONG**.
- **Vật thể nằm ngang theo `+Z` (thân cá, sói, cần câu/kiếm gắn vào nắm tay `foreR`)**:
  - `rotX > 0`: chúc mũi **XUỐNG** | `rotX < 0`: ngóc mũi **LÊN**.
  - Cần câu / kiếm dài gắn trên `foreR` phải dựng dọc **`+Z` cục bộ** của `foreR` (vuông góc cẳng tay `[0, -1, 0]`). Tuyệt đối không dựng dọc `+Y` cục bộ vì khi gập khuỷu `foreR`, vật dụng sẽ chĩa ngược vào đầu/mặt nhân vật.

---

## 4. Công Thức Vẽ Từng Loại Asset Đẹp Ở 64×64

### A. Player / Nhân vật (`size: 64, pitch: 20, scale: 1.24`)
- **Tỷ lệ vàng chibi-action (Alabaster Dawn)**: Tổng chiều cao ~38–42 đơn vị 3D (`hips` ở `y=18.2`, chân `14.8`, thân `10.8`, đầu `8.5`). Đầu chiếm ~25–28% chiều cao, vai chữ V rộng (`r1=3.55` trên ngực, eo `2.6`).
- **Mặt có đường cằm**: Ghép 2 `ellipsoid` chồng lên nhau (hộp sọ rộng + cằm thon hẹp ở `y=2.2`) thay vì 1 khối cầu tròn. Mắt dùng `type: "eye", style: "pixel"` ở `z=3.72`, đặt lông mày ở `y=4.55`.
- **Phụ kiện bất đối xứng**: Áo choàng 2 đốt lệch 1 bên vai (`cloak` → `cloakTip`), tóc đuôi lệch (`hairTail` → `hairTip`), vạt áo xẻ 3 mảnh (`skirtL/R/Back`). Dùng 1–2 chấm `crystal` phát sáng ở thắt lưng/ngực/chuôi kiếm.

### B. Động vật 4 chân (`quadruped`)
- Tách ngực (`chest`) và hông (`root`) với 4 chân có khớp gối (`frontUpper/Lower`, `backUpper/Lower`), bàn chân `ellipsoid` sáng màu hơn ống chân để đọc rõ nhịp bước.
- Luôn có xương `jaw` (há miệng gầm/cắn), `earL/R` và đuôi 2–3 đốt vẫy trễ pha.

### C. Cá & Thủy sinh (`fish`)
- Sóng bơi hình sin: `head` (`±6°`), `root` (`±10°`), `midBody` (`∓22°`), `tailBase` (`∓28°`), `tailFin` (`∓34°`) lệch pha tạo độ dẻo.
- Khi cá cắn câu/quẩy, xương `hook` (dây câu + phao) phải **khử xoay ngược** (`hook.rot ≈ -root.rot`) để dây luôn căng thẳng lên trên dù thân cá xoắn lộn.

### D. Cây (`tree`) & Cỏ (`grass`)
- **Cây**: Thân thuôn (`capsule` `r0=3.6 → r1=2.3`) + rễ bạnh ở gốc; tán lá chia ít nhất **4 cụm chồng tầng** (`canopyMain`, `canopyL`, `canopyR`, `canopyTop`) dùng 3 cấp xanh (`leafDark` ở dưới, `leafMid` ở giữa, `leafTop` sáng trên đỉnh) + quả/hoa nhỏ tạo điểm nhấn.
- **Cỏ**: Gốc đất `ellipsoid` dẹt + 5–7 ngọn cỏ `capsule` vuốt nhọn (`r0=1.0 → r1=0.24`), mỗi nhánh nghiêng góc khác nhau để khi thổi gió tạo làn sóng tự nhiên.

### E. Nước (`water_fx`) & Gió (`wind_fx`)
- **Nước**: Đĩa nước 3 vòng đồng tâm (đậm → lam sáng → bọt trắng) + 2–3 mào sóng `crest` bật lên + giọt bắn `drop` tách rời chuyển động parabol (`y` tăng mạnh ở `t=0.25` rồi rơi xuống).
- **Gió**: 2 dải `capsule` uốn vòng xoắn đối xứng (`windWhite` + `windTeal`) quay `rotY 0→180°` kèm 2–3 chiếc lá xoay theo quỹ đạo xoáy. Độ dày nét `r >= 0.30` để không đứt đoạn ở 64×64.

---

## 5. Cách Tự Soi & Sửa Khi Bị Xấu, Lệch Tỷ Lệ Hoặc Đặt Sai Chỗ

Luôn chạy `node rig3d-doctor.mjs check <spec.rig3d.json>` **VÀ** mở `preview_8dir.png` + `preview_<clip>.png` kiểm tra các lỗi kinh điển sau:

| Triệu chứng nhìn thấy | Nguyên nhân gốc | Cách sửa dứt điểm |
|---|---|---|
| **Mất mắt ở góc `S`** | Mái tóc/nón `ellipsoid` lồi ra trước `eye.z` hoặc phủ vào `y` mắt. | Đẩy `eye.pos[2]` lên `+0.15`, hoặc nâng tâm `hair` lên `y` cao hơn / kéo lùi `-Z`. |
| **Chữ thập tay/kiếm/cần xuyên vào đầu/ngực** | Vũ khí đặt sai trục trên `foreR` (dọc `+Y` thay vì `+Z`), hoặc `armR.rotZ` ngược dấu. | Chuyển shape vũ khí sang hướng `+Z` cục bộ của `foreR`; chỉnh `rodBase.rotX` ngả ra trước `+15°..+40°`. |
| **Cầm 2 tay bị hở / lệch tay trái** | Chỉnh `armL`/`foreL` bằng tay theo cảm tính. | Chạy `node rig3d-doctor.mjs solve-grip <file> --clip <clip> --bone rodBase --local 0,-0.1,-1.5 --write` để giải chính xác 100%. |
| **Cụt đầu/mũi kiếm/đuôi chạm mép ô 64×64** | `edgeHits > 0` do vung tay quá ngang ở `swing` hoặc `pickup`, hoặc `canvas.scale` quá to. | Xem `doctor` báo `clip:dir#frame` nào bị dính biên: gập nhẹ khuỷu/ngẩng mũi vật dụng trong keyframe đó (không cần thu nhỏ cả nhân vật). |
| **Nhân vật lùn vuông / chân cụt** | Đầu quá to (>35% chiều cao), chân quá ngắn, tay dùng `box`. | Giữ chân ≥ 38% chiều cao, dùng `capsule` thuôn từ vai xuống eo và tách `footL`/`footR`. |
| **Nét mảnh bị mất hạt (đứt nét ở 64px)** | Bán kính `capsule` < `0.20` (dây câu, cành nhỏ, vây). | Nâng `r0`/`r1 >= 0.24` (dây mảnh) hoặc `>= 0.35` (dải gió, chóp kiếm). |
| **Z-fighting / nhấp nháy ở góc `N`, `NE`, `NW`** | Tóc sau, áo choàng, khiên nằm trùng `z` với lưng (`torso`). | Lùi lớp sau ra `z <= -1.8..-2.6` hoặc mở `preview_8dir_mask.png` xem mảng màu có bị rách lỗ chỗ không. |
