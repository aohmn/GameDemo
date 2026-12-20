# GameDemo — AGENTS.md (Root)

**Game Câu Cá Tu Tiên** mobile thuần (Android trước, sẵn sàng iOS). Phong cách **2.5D pixel art Tiên Hiệp / Tu Tiên (kiểu *Alabaster Dawn*) đặt trong map 3D** phối cảnh nhẹ để đọc rõ độ sâu bờ nước, linh tuyền và địa hình.

- **Engine**: Godot **4.8** · GDScript (static typing) · Renderer: **`GL Compatibility`** (OpenGL ES 3.0) · Physics: **`Jolt Physics`**
- **Mục tiêu**: Điện thoại thuần (touch-first, màn hình ngang `landscape`, 60 FPS máy tầm trung)
- **Tool asset**: `SpriteStudio/` (**CHỈ ĐỌC**, không xả file nháp vào trong)

---

## 1. Quy tắc làm việc cho AI (tiết kiệm token)

1. **Chỉ đọc đúng `AGENTS.md` cần dùng**: Đọc file này + `src/<module>/AGENTS.md` của module đang làm. KHÔNG quét cả repo.
2. **Một tác vụ = một module**: Chỉ sửa file bên trong folder module được giao. Cần đổi module khác → DỪNG lại và báo (trừ thêm dòng autoload cho module mới).
3. **Mỗi module hoạt động độc lập, chỉ gọi nhau bằng API**:
   - Mỗi module (`core`, `world`, `player`, `fishing`, `inventory`, `ui`) tự quản lý toàn bộ scene, script, state và tài nguyên nội bộ; phải chạy/test độc lập được mà không phụ thuộc ruột module khác.
   - **Chỉ giao tiếp qua Public API & Signal** đã khai báo trong `src/<module>/AGENTS.md` (hoặc qua tầng nối `src/main_bridge.gd`).
   - Cấm `get_node()` / `$NodePath` chọc vào cây node module khác, cấm gọi hàm/biến nội bộ (`_...`), cấm `preload()` / `load()` scene hoặc script nội bộ module khác.
   - Signal payload và giá trị trả về chỉ dùng kiểu nguyên thủy, `Vector2`/`Vector3`, ID (`StringName`) hoặc `Dictionary` bản sao — **không truyền `Node`, không lộ `Array`/`Dictionary` tham chiếu nội bộ**.
   - Lỗi hoặc thay đổi thuộc module nào phải sửa gọn trong `src/<module>/`; nếu thay đổi Public API bắt buộc cập nhật `src/<module>/AGENTS.md` đi kèm.
4. **Dữ liệu = `.tres` Resource**: Thông số cá, cần câu, mồi, điểm câu, biome lưu bằng `.tres`. Khi viết tay `.tres`: copy format có sẵn, **không bịa `uid`**. Không dùng JSON cho gameplay (trừ `rig.json`/`.asset.json` từ Sprite Studio).
5. **Làm đúng phạm vi**: Không tự thêm tính năng, không refactor, không tạo thư mục `docs/` khi chưa được yêu cầu.
6. **Giới hạn độ dài code**: Bắt buộc mỗi file code dưới **150 dòng**. Nếu vượt ngưỡng phải tách nhỏ theo trách nhiệm.
7. **Rà soát & chờ duyệt trước khi sửa**: Trước khi sửa code, phải rà soát các file liên quan, báo cáo phương án ngắn gọn và **chờ người dùng duyệt** mới bắt đầu sửa.

---

## 2. Quy chuẩn Đồ họa (2.5D kiểu *Alabaster Dawn* trong map 3D)

- **Camera**: `Perspective` FOV hẹp (`32°–38°`), góc nghiêng `~42°–48°` để tách rõ **bờ đất – bậc đá – mặt nước – độ sâu**.
- **Tỉ lệ chuẩn**: `1m Godot = 32px` (`PPU = 32`, `pixel_size = 0.03125`). Nhân vật cao `~1.6–1.8m`.
- **Bảng màu**: Khóa theo `SpriteStudio/presets/fantasy_hd2d.palette.json` (nắng ấm, bóng lạnh `#2d2642`/`#403759`, mực viền `#1b1526`, giảm bão hòa nền để nhân vật/phao/telegraph nổi bật).
- **Texture & Billboard**: `TEXTURE_FILTER_NEAREST`, atlas có `--pad 1` (chống lem viền mobile), nhân vật/prop dùng `BILLBOARD_FIXED_Y`, cây/prop đặc dùng `alpha_scissor` (`0.5`).
- **Ánh sáng `GL Compatibility`**: 1 `DirectionalLight3D` ấm + `WorldEnvironment` ambient lạnh + blob shadow dưới chân. Không phụ thuộc HDR, SSR, SSAO hay real-time shadow nặng.
- **Asset**: Mọi file nháp khi gọi `SpriteStudio/` đặt trong `.sprite-work/` (thêm vào `.gitignore`), xuất file sạch vào `assets/`, xong việc xóa `.sprite-work/`.

---

## 3. Quy chuẩn Mobile thuần & GDScript

- **Touch-first**: Chỉ dùng cảm ứng (`InputEventScreenTouch`, `InputEventScreenDrag`, `TouchScreenButton`, Input Action). Cấm phụ thuộc chuột phải, hover, bàn phím.
- **Safe Area & Nút bấm**: Mọi UI bám `Anchor` và chừa `DisplayServer.get_display_safe_area()`. Nút gameplay ≥ `72×72px` (viewport `1280×720`), `focus_mode = FOCUS_NONE`.
- **Hiệu năng**: Không `load()`, `get_node()` hay cấp phát mảng/dict lớn trong `_process()` / `_physics_process()`. Dùng object pool cho VFX/nước bắn/bọt cá. Giới hạn atlas `≤ 2048px`.
- **GDScript**: Static typing đầy đủ (`Array[T]`, tham số, kiểu trả về), `snake_case`, signal ở **thì quá khứ**.
- **Lifecycle**: Xử lý `NOTIFICATION_APPLICATION_PAUSED` (tạm dừng + lưu ngay), `RESUMED`, `WM_GO_BACK_REQUEST` trong `src/core/`.
- **Đa ngôn ngữ (i18n)**: Hỗ trợ `VI` và `EN`, mặc định `EN`. Không hardcode chuỗi hiển thị UI/gameplay; dùng key dịch (`tr()` / bảng dịch chuẩn).

---

## 4. Bản đồ Module (tự quản lý)

| Module | Đường dẫn | Trách nhiệm | API / Autoload |
|---|---|---|---|
| **Core** | `src/core/AGENTS.md` | State app, mobile lifecycle, lưu game, audio, haptic | `GameState`, `SaveManager`, `AudioManager`, `Haptics` |
| **World** | `src/world/AGENTS.md` | Map 3D, mặt nước, điểm câu, prop 2.5D, ánh sáng biome | `WorldAPI` |
| **Player** | `src/player/AGENTS.md` | Di chuyển chạm, camera 2.5D, rig `humanoid_15bone` (idle/walk/fishing) | `PlayerAPI` |
| **Fishing** | `src/fishing/AGENTS.md` | Vòng lặp câu cá: quăng → chờ → cắn → kéo/giữ căng → bắt/sổng | `FishingAPI` |
| **Inventory** | `src/inventory/AGENTS.md` | Dữ liệu cá/cần/mồi `.tres`, giỏ cá, tiền, nâng cấp, từ điển cá | `InventoryAPI` |
| **UI** | `src/ui/AGENTS.md` | Safe area, joystick, nút câu/kéo, thanh căng dây, popup, HUD | `HudAPI` |

**Tool ngoài**: `SpriteStudio/AGENTS.md` (chạy CLI từ gốc `GameDemo/`, không sửa/xả file vào `SpriteStudio/`).

---

## 5. Tự kiểm tra & Báo cáo sau mỗi tác vụ

- **Self-check tĩnh**: cú pháp, tab/indent, static type khớp, đường dẫn `res://...` tồn tại, `ext_resource` hợp lệ (không bịa `uid`), signal khớp tên + số lượng + kiểu tham số.
- **Cập nhật**: sửa file list, API (nếu đổi) và checkbox roadmap trong đúng `src/<module>/AGENTS.md`.
- **Commit 1 dòng**: `<module>: <mô tả ngắn>`
- **Báo cáo ≤ 5 dòng**: file đã sửa · cách test trên điện thoại · rủi ro đã biết.
