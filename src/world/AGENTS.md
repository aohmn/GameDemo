# src/world/ — AGENTS.md

Quản lý **map 3D** phong cách 2.5D Tiên Hiệp / Tu Tiên (*Alabaster Dawn*): địa hình phân tầng có độ cao rõ, linh đàm, các điểm câu linh ngư (fishing spots), prop 2.5D billboard và ánh sáng theo biome.

## File trong module
- `world_api.gd` — Autoload/entry `WorldAPI`
- `biome_data.gd` — `Resource` cấu hình ánh sáng/màu nước/sương mù
- `data/biomes/pond_morning.tres` — Biome mẫu (nắng ấm, ambient lạnh `#403759`)
- `fishing_spot.gd` — Vùng nước câu được (`spot_id`, `water_level_y`, `biome_id`)
- `shaders/pond_water.gdshader` — Shader mặt nước GLES 3.0 nhẹ (không `hint_screen_texture`)
- `starter_pond.tscn` — Map mở đầu 3D (Linh Tuyền Cốc: thác linh tuyền, cầu gỗ cổ, đào tiên, trúc, tùng cổ)
- `references/waterfall_pond_ref.jpg` — Ảnh tham khảo bố cục địa hình cho map mở đầu (`starter_pond`)

## Map mở đầu: `starter_pond` (Linh Tuyền Cốc)
- **Tài liệu tham khảo bố cục**: `src/world/references/waterfall_pond_ref.jpg`
- **Bố cục & chủ đề Tu Tiên**:
  - **Cầu gỗ cổ** ở bờ giữa bên trái (trụ đèn lồng đỏ-vàng mái cong, giỏ trúc + hồ lô, rương gỗ phong ấn ngọc), điểm đứng câu chính hướng vào linh đàm sâu.
  - **Lối đá & bậc thang** dẫn từ bờ cỏ cao bên trái xuống đầu cầu.
  - **Thác linh tuyền 2 tầng** đổ từ suối phía trên bên phải xuống đàm, tạo dải bọt sáng ở chân thác.
  - **Vách đá phân tầng** (`0.5m–1.0m`) phủ rêu/dây leo bao quanh đàm để đọc rõ độ cao từ góc camera `42°`.
  - **Phân vùng nước**: nước nông xanh ngọc ven bờ (có khóm trúc non, đá linh tuyền, liên hoa) chuyển sang vùng linh đàm xanh đậm ở giữa hồ.
  - **Prop 2.5D Tu Tiên**: cây đào tiên (hoa hồng phớt), tùng cổ thụ, bụi cỏ, hoa dại.

## Public API
- **`WorldAPI`**:
  - `func load_zone(zone_id: StringName) -> void`
  - `func get_current_zone_id() -> StringName`
  - `func get_spawn_position(spawn_id: StringName = &"default") -> Vector3`
  - `func query_fishing_spot_at(world_pos: Vector3) -> StringName` *(trả `StringName("")` nếu không phải vùng câu)*
  - `func get_spot_info(spot_id: StringName) -> Dictionary` *(`{water_y, biome_id, center, radius}`)*
  - `func get_water_height_at(world_pos: Vector3) -> float`
  - Signal: `zone_loaded(zone_id: StringName)`, `spot_availability_changed(spot_id: StringName, active: bool)`

## Quy tắc riêng (2.5D trong 3D)
- **Tỉ lệ**: `1m = 32px` (`PPU = 32`). Bậc đá/bờ kè chuẩn cao `0.5m–1.0m` để đọc rõ độ cao từ góc camera `42°–48°`.
- **Ánh sáng `GL Compatibility`**: 1 `DirectionalLight3D` ấm + `WorldEnvironment` ambient lạnh (`#2d2642`/`#403759`). Không bật HDR/SSAO/SSR/shadow nặng.
- **Mặt nước**: shader GLES 3.0 nhẹ (không `hint_screen_texture` nặng), luôn có dải bọt sáng sát mép đất (`foam #d9f4f5`) để tách cao độ bờ – nước.
- **Prop 2.5D** (cây, bụi cỏ, đèn, đá): `Sprite3D` với `BILLBOARD_FIXED_Y`, `TEXTURE_FILTER_NEAREST`, `alpha_scissor = 0.5` để giảm overdraw mobile.
- Dữ liệu điểm câu & biome dùng `.tres`, không hardcode.
- **Tham chiếu bố cục map mở đầu**: Bám sát `src/world/references/waterfall_pond_ref.jpg` (cầu gỗ, bậc đá 0m/1m/2m, thác nước góc phải, bọt bờ nước).

## Roadmap
- [x] `biome_data.gd` + 1 `.tres` nắng ấm/bóng lạnh
- [x] `WorldAPI` + `fishing_spot.gd`
- [x] Map mẫu 3D đầu tiên (bờ cỏ, bậc đá `1m`, cầu gỗ, mặt nước có bọt mép)
