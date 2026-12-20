# src/inventory/ — AGENTS.md

Quản lý **dữ liệu linh ngư, linh cần, linh nhĩ** (`.tres`), túi trữ vật (giỏ cá đã bắt), đồ giám linh ngư (kỷ lục cân nặng), linh thạch (tiền tệ) và nâng cấp/mua sắm.

## File trong module
- `inventory_api.gd` — Autoload/entry `InventoryAPI`
- `fish_data.gd` — `Resource` cá (`fish_id`, `display_name`, `rarity`, `min_weight_g`, `max_weight_g`, `stamina`, `pull_force`, `spots`, `base_price`, `icon_path`)
- `data/fish/*.tres` — Danh sách cá (5 mẫu: `pond_minnow`, `silver_crucian`, `moss_carp`, `blue_catfish`, `waterfall_trout`)
- `data/rods/*.tres` — Danh sách cần câu
- `data/baits/*.tres` — Danh sách mồi

## Public API
- **`InventoryAPI`**:
  - `func get_fish_pool(biome_id: StringName) -> Array[StringName]`
  - `func get_fish_stats(fish_id: StringName) -> Dictionary` *(trả bản copy thông số gameplay cần cho `fishing`)*
  - `func get_equipped_rod_id() -> StringName`
  - `func get_equipped_bait_id() -> StringName`
  - `func equip_rod(rod_id: StringName) -> bool`
  - `func equip_bait(bait_id: StringName) -> bool`
  - `func record_catch(fish_id: StringName, weight_g: int) -> Dictionary` *(`{is_new, is_record, price}`)*
  - `func sell_all_fish() -> int`
  - `func get_gold() -> int`
  - `func get_bag_summary() -> Array[Dictionary]`
  - Signal: `gold_changed(new_gold: int)`, `bag_changed(total_count: int)`, `equipment_changed(slot: StringName, item_id: StringName)`, `fish_record_updated(fish_id: StringName, weight_g: int)`

## Quy tắc riêng
- Dữ liệu tĩnh (cá, cần, mồi) bắt buộc dùng `.tres` Resource, không hardcode bảng số trong `.gd`.
- Dữ liệu động (tiền, cá trong giỏ, kỷ lục, cần đang cầm) lưu qua `SaveManager` của `src/core/`.
- Trả ID (`StringName`) hoặc `Dictionary` bản sao dữ liệu nguyên thủy; không expose tham chiếu `Array`/`Dictionary` nội bộ cho module khác sửa thẳng.
- Không xử lý vẽ UI hay tính lực kéo câu cá ở đây.

## Roadmap
- [x] `fish_data.gd` + 5 cá `.tres` mẫu
- [x] `InventoryAPI` (giỏ cá, tiền, kỷ lục, equip)
- [x] Tích hợp lưu/tải với `SaveManager`
