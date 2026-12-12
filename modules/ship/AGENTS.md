# AGENTS — SHIP

## Vai trò
SHIP sở hữu phương tiện thuyền: scene 3D, chuyển động, trạng thái lái và API công khai. Godot 4.8, Android landscape, touch-first.

## Phạm vi
- SHIP sở hữu chuyển động thuyền; CONTROL cung cấp joystick, camera và camera yaw qua API.
- MAP sở hữu biển/vùng; BASE sở hữu đảo và bến; FISHING sở hữu gameplay câu cá.
- Không sở hữu joystick, camera orbit, gameplay câu cá, dữ liệu vùng biển, tiền hoặc mở khóa.
- Module khác chỉ dùng scene/API công khai trong api/; không truy cập node tree hoặc presentation.
- Không phụ thuộc implementation MAP/BASE/FISHING; giao tiếp qua public API/signals/IDs.

## Quy tắc
- GDScript typed, snake_case, tối đa 149 dòng vật lý mỗi file.
- Static review only; không chạy Godot/editor/binary và không tuyên bố đã test Android.
- Chỉ đánh dấu roadmap hoàn thành sau khi chủ dự án xác nhận Android.

## Public API
Scene: res://modules/ship/api/ship_vessel.tscn; root script: ShipVessel.
- set_controls_enabled(enabled: bool): bật/tắt lái.
- `set_camera_active(active: bool) -> void`: chuyển tiếp yêu cầu bật/tắt camera rig CONTROL qua public API.
- request_stop(): bỏ ga, thuyền giảm tốc theo quán tính.
- get_position_snapshot() -> Vector3: vị trí world.
- `get_heading_degrees() -> float`: hướng mũi thuyền.
- `get_boarding_world_position() -> Vector3`: vị trí world-space an toàn của nhân vật trên boong để consumer BASE dùng khi handoff; trả `Vector3.ZERO` nếu thuyền chưa neo hoặc đã onboard.
- `moor_at_berth(berth_id: StringName, world_position: Vector3, heading_degrees: float) -> bool`: nhận berth ID và transform world-space từ BASE, đưa thuyền tới vị trí neo và khóa chuyển động DRIVE; từ chối berth ID không hợp lệ, dữ liệu không hữu hạn hoặc khi đang có chuyển tiếp boarding.
- `release_mooring() -> bool`: nhả neo để thuyền có thể di chuyển; trả `false` nếu thuyền không ở trạng thái neo.
- `is_moored() -> bool`: kiểm tra trạng thái neo.
- `get_moored_berth_id() -> StringName`: trả ID berth đang neo, hoặc `&""` nếu không neo.
- `get_player_facing_direction() -> Vector3`: hướng mặt world-space đã chuẩn hóa của nhân vật trên boong (`PlayerVisual` hướng `-Z`).
- `has_rod_tip() -> bool`: kiểm tra cần câu trên tay nhân vật đã sẵn sàng và đang hiển thị hay chưa.
- `get_rod_tip_position() -> Vector3`: đầu cần world-space thực tế trên tay nhân vật (báo lỗi qua `push_error` và trả `Vector3.ZERO` nếu chưa sẵn sàng).
- set_rod_tension(tension: float): điều khiển độ uốn cần, nhận tension 0–100 từ consumer.
- `set_player_pose(pose: StringName)`: chuyển tiếp tư thế câu cá (`&"idle"`, `&"charge"`, `&"wait"`, `&"reel"`) tới `PlayerVisual` trên boong.
- `set_player_charge(ratio: float)`: chuyển tiếp tỉ lệ gồng cần (`0..1`) tới `PlayerVisual` trên boong.
- `set_player_tension(value: float)`: chuyển tiếp lực căng dây (`0..100`) tới `PlayerVisual` trên boong.
- `play_player_once(anim_name: StringName)`: chuyển tiếp animation một lần (`&"cast"`, `&"bite"`, `&"victory"`, `&"fail"`) tới `PlayerVisual` trên boong.
- `set_player_look_at(world_point: Vector3)`: chuyển tiếp điểm nhìn world-space tới `PlayerVisual` trên boong.
- `clear_player_look()`: xóa mục tiêu nhìn của `PlayerVisual` trên boong.
- `is_onboard() -> bool`: kiểm tra trạng thái người chơi đang ở trên thuyền (`SHIP` sở hữu trạng thái onboard/ashore).
- `request_boarding(berth_id: StringName, dock_position: Vector3) -> bool`: chỉ chấp nhận khi thuyền đang neo đúng `berth_id`; từ chối nếu đang onboard, có chuyển tiếp đang chờ hoặc vị trí bến không hợp lệ; lưu `pending` và phát `boarding_requested`.
- `confirm_boarding(berth_id: StringName, dock_position: Vector3) -> bool`: chỉ chấp nhận khi vẫn đang neo đúng berth, đang chờ boarding và khớp đúng `berth_id` + `dock_position`; xóa pending, đặt `onboard = true`, chuyển SHIP sang WALK và phát `boarded`.
- `request_disembark() -> bool`: chỉ chấp nhận khi đang onboard và thuyền vẫn neo đúng berth đã boarding; từ chối khi đang ngoài biển hoặc có chuyển tiếp đang chờ; đặt pending disembark và phát `disembark_requested`.
- `confirm_disembark() -> bool`: chỉ chấp nhận khi vẫn neo đúng berth đã boarding và đang chờ disembark; xóa pending, đặt `onboard = false`, dừng ga/đi bộ, chuyển SHIP về DRIVE và phát `disembarked`.
- `cancel_pending_transition() -> bool`: hủy chuyển tiếp đang chờ (xóa pending, `pending_berth_id`, `pending_dock_position`), giữ nguyên trạng thái `onboard` và berth hiện tại; trả `false` nếu không có chuyển tiếp nào đang chờ.
- Signals: `controls_enabled_changed(enabled: bool)`, `boarding_requested(berth_id, dock_position)`, `disembark_requested(berth_id, dock_position)`, `boarded(berth_id, dock_position)`, `disembarked(berth_id, dock_position)`.

Consumer chỉ gọi method public; không đọc biến nội bộ hoặc node con.

## File sở hữu
- api/ship_vessel.tscn: public CharacterBody3D, collision và CONTROL rig + presentation.
- `api/ship_vessel.gd`: chuyển động, API camera handoff, điều khiển 2 chế độ (`DRIVE` mặc định / `WALK` đi bộ trên boong) và public API vị trí/hướng/đầu cần/độ uốn cần.
- `core/ship_drive_physics.gd`: helper tính vận tốc, gia tốc/quán tính và góc xoay khi lái thuyền.
- `core/ship_mooring_state.gd`: lưu trạng thái neo, berth ID và xác thực berth ID theo danh sách công khai nội bộ của SHIP.
- `presentation/ship_presentation.gd`: điều phối dựng tàu voxel, bob/roll, `ShipDeckWalker` và stand points; cung cấp vị trí world-space của nhân vật trên boong qua API nội bộ cho `ShipVessel` (đã bỏ cần câu gắn trên mũi tàu).
- `presentation/ship_deck_walker.gd`: điều khiển nhân vật đi bộ trên boong trong không gian local của thuyền, instance `res://modules/player/api/player_visual.tscn` và gắn `res://modules/rod/api/rod_visual.tscn` vào `RodGripMarker` theo `RodAPI.get_equipped_rod_id()`.
- `presentation/ship_mode_hud.gd`: nút chạm chuyển chế độ `ĐI BỘ` / `LÁI THUYỀN` thuộc SHIP.
- presentation/ship_palette.gd: bảng màu và hằng số kích thước/cao độ boong (`DECK_Y`, `VOXEL`).
- presentation/ship_mesh_emitter.gd: `SurfaceTool` dựng box mesh vertex-color.
- presentation/ship_hull_builder.gd: thân tàu 4.6 x 14 m, mũi nhọn và viền xanh.
- presentation/ship_deck_builder.gd: boong phẳng mở rộng và lan can quanh mũi.
- presentation/ship_cabin_builder.gd: cabin 2 tầng ở đuôi tàu, mái xanh, cột radar.
- presentation/ship_props_builder.gd: placeholder người câu (`ANGLER_PLACEHOLDER`) và phao cứu sinh.
- `presentation/ship_stand_points.gd`: 6 `Marker3D` (`StandPoint_0`..`StandPoint_5`) dọc lan can boong trước.

## Phụ thuộc
- CONTROL: public control_rig.tscn, joystick signal, camera yaw và follow position.
- PLAYER: public `res://modules/player/api/player_visual.tscn` được instance trong `ShipDeckWalker` (khởi đầu tại vị trí `StandPoint_0`) để hiển thị nhân vật ngư dân trên boong; không truy cập node con hoặc implementation nội bộ của PLAYER.
- MAP instances public ship_vessel.tscn.
- ROD: dùng public `res://modules/rod/api/rod_api.gd` (`initialize()`, `load_equipment()`, `get_equipped_rod_id()`) và `res://modules/rod/api/rod_visual.tscn` (`setup()`, `get_tip_local_position()`) để hiển thị cần câu trên tay nhân vật và trả về vị trí đầu cần world-space.
- ROADMAP_SHIP.md là checklist chính; mọi checklist chờ chủ dự án xác nhận Android.
