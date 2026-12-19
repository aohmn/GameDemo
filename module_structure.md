# Cấu trúc module độc lập

## Nguyên tắc chính

- Mỗi hệ thống lớn có một thư mục riêng dưới `module/`: `player/`, `fishing/`, `fish/`, `inventory/`, `ui/`...
- Mỗi map là một module con riêng trong `module/maps/`. Ví dụ: `map_tan_thu/`, `map_ben_tau/`. Phần hình ảnh runtime của map chỉ dùng mesh và shader, không dùng texture/hình asset; sprite asset thuộc player, fish và UI.
- Module sở hữu logic, dữ liệu và tài nguyên riêng. Module khác chỉ dùng **API công khai** của nó, không gọi script nội bộ hoặc tự sửa trạng thái bên trong.
- API dùng hàm để nhận lệnh/truy vấn và signal để phát sự kiện. `GameRoot` khởi tạo các module, truyền API cần thiết và kết nối chúng.
- Mỗi module có thể chạy riêng trong `demo.tscn` bằng dữ liệu giả. Không cần mở toàn bộ game để làm việc trên một module.

## Cấu trúc thư mục

```text
res://
├── project.godot
├── app/
│   ├── boot.tscn
│   ├── game_root.tscn
│   └── game_root.gd                 # lắp ghép module, không chứa luật gameplay
├── module/
│   ├── maps/
│   │   ├── maps_api.gd              # tải/chuyển map qua API
│   │   ├── map_contract.gd          # giao diện chung mà mỗi map phải đáp ứng
│   │   ├── map_tan_thu/             # map Bến Đò Cây Gạo trong roadmap_1.md
│   │   │   ├── map_module.gd
│   │   │   ├── map.tscn
│   │   │   ├── procedural_map.gdshader
│   │   │   ├── data/
│   │   │   │   ├── map_info.tres
│   │   │   │   ├── fishing_spots.tres
│   │   │   │   └── spawn_points.tres
│   │   │   ├── demo.tscn
│   │   │   └── README.md
│   │   └── map_ben_tau/             # map bến tàu riêng, thêm khi bắt đầu thiết kế
│   │       ├── api.gd
│   │       ├── map_module.gd
│   │       ├── map.tscn
│   │       ├── procedural_map.gdshader
│   │       ├── data/
│   │       ├── demo.tscn
│   │       └── README.md
│   ├── fishing/                     # cơ chế câu và trang bị câu
│   │   ├── api.gd
│   │   ├── fishing_module.gd
│   │   ├── mechanics/
│   │   │   ├── cast_controller.gd
│   │   │   ├── bite_controller.gd
│   │   │   ├── reel_controller.gd
│   │   │   └── line_tension.gd
│   │   ├── equipment/
│   │   │   ├── rods/                # định nghĩa và chỉ số cần câu
│   │   │   ├── baits/               # định nghĩa mồi và tác dụng
│   │   │   └── lines/               # độ bền, sức kéo, độ căng dây
│   │   ├── demo.tscn
│   │   └── README.md
│   ├── player/                      # nhân vật, di chuyển và ngoại hình
│   │   ├── api.gd
│   │   ├── player_module.gd
│   │   ├── player.tscn
│   │   ├── assets/
│   │   │   ├── player_farmer_sheet.png
│   │   │   ├── player_farmer_sheet.png.import
│   │   │   └── player_farmer_assetpack.zip
│   │   ├── movement/
│   │   │   └── player_controller.gd
│   │   ├── appearance/
│   │   │   ├── appearance_controller.gd
│   │   │   ├── hair/                # kiểu tóc và dữ liệu tóc
│   │   │   ├── clothes/             # áo, quần, giày, phụ kiện
│   │   │   └── palettes/            # bảng màu nhân vật
│   │   ├── data/
│   │   │   └── player_profile.gd
│   │   ├── demo.tscn
│   │   └── README.md
│   ├── fish/                        # loài cá và điều kiện xuất hiện
│   │   ├── api.gd
│   │   ├── fish_module.gd
│   │   ├── species/
│   │   │   ├── fish_definition.gd
│   │   │   └── data/                # cá rô đồng, cá diếc, cá trê nhỏ...
│   │   ├── habitats/
│   │   │   └── fish_table.gd        # bảng cá theo map/điểm câu
│   │   ├── presentation/            # sprite, hoạt ảnh, hình trong sổ cá
│   │   ├── demo.tscn
│   │   └── README.md
│   ├── inventory/                   # số lượng vật phẩm và cá đã sở hữu
│   │   ├── api.gd
│   │   ├── inventory_module.gd
│   │   ├── inventory_state.gd
│   │   ├── demo.tscn
│   │   └── README.md
│   ├── shop/                        # cửa hàng dụng cụ: danh mục, mua bán, UI cửa hàng
│   │   ├── shop_module.gd
│   │   ├── shop_catalog.gd
│   │   ├── shop_ui.tscn
│   │   └── shop_item_row.gd
│   ├── input/                       # chạm là chính; chuẩn hóa thành action
│   │   ├── input_module.tscn
│   │   └── input_module.gd          # phát world_tap và movement_input_changed
│   ├── interaction/                 # chọn vật thể/điểm tương tác
│   ├── progression/                 # nhiệm vụ, mở map, phần thưởng
│   ├── ui/                          # HUD, túi đồ, sổ cá, màn hình bắt cá
│   ├── save/                        # lưu và tải snapshot
│   ├── audio/                       # nhạc, âm thanh môi trường, hiệu ứng
│   └── settings/                    # âm thanh, rung, đồ họa, điều khiển
├── shared/
│   └── contracts/                   # kiểu dữ liệu giao tiếp tối thiểu giữa module
│       ├── fishing_request.gd
│       ├── fishing_spot_info.gd
│       ├── catch_record.gd
│       └── player_appearance.gd
└── assets/
    └── common/                      # chỉ chứa asset thật sự dùng chung
```

Đây là cấu trúc đích; không tạo hàng loạt file rỗng. Mỗi module công khai một façade duy nhất, đặt tên `api.gd` hoặc `*_module.gd`; khi triển khai đầy đủ, bổ sung `README.md` và `demo.tscn`. Nội dung riêng của module đặt bên trong thư mục của nó, tránh thư mục `content/` chung làm mờ quyền sở hữu.

## Ranh giới trách nhiệm

| Module | Tự quản lý | Không quản lý |
|---|---|---|
| `maps/map_tan_thu`, `maps/map_ben_tau` | Scene 3D dựng bằng mesh/shader, va chạm, điểm xuất hiện, lối ra, điểm câu và danh sách môi trường của map; không chứa texture asset | Luật câu, dữ liệu toàn bộ loài cá, trạng thái player |
| `fishing` | Quăng cần, phao/cá cắn, kéo cá, độ căng và đứt dây; dữ liệu cần, mồi, dây và cách chúng ảnh hưởng cơ chế | Số lượng đồ người chơi đang sở hữu, danh sách loài cá toàn game, giao diện |
| `player` | Di chuyển, idle/walk/fishing theo bốn hướng, hồ sơ, kiểu tóc, quần áo và ngoại hình đang mặc | Danh mục cá, logic câu cá, số lượng đồ sở hữu |
| `fish` | Định nghĩa các loài, hành vi/độ khó, môi trường và bảng chọn cá | Cơ chế kéo dây, túi cá của người chơi, giao diện câu |
| `inventory` | Số lượng mồi/dụng cụ, cá bắt được, đồ đã sở hữu và trang bị đang chọn | Định nghĩa chỉ số cần/mồi/dây hoặc cách câu hoạt động |
| `input` | Chuyển chạm màn hình và vector joystick ảo thành signal gameplay | Đọc thiết bị bàn phím, chuột hoặc tay cầm; quy tắc di chuyển/câu cá |
| `interaction` | Nhận biết mục tiêu gần player và gửi yêu cầu tương tác | Hành vi cụ thể của map, player hoặc fishing |
| `progression` | Nhiệm vụ, điều kiện mở map và phần thưởng | Thực hiện câu cá hoặc dựng map |
| `ui` | HUD, joystick ảo, nút hành động và hub Sổ tay (sổ cá, túi đồ, bản đồ, nhiệm vụ); phát lệnh UI qua signal/API | Là nguồn dữ liệu gốc cho gameplay |
| `shop` | Danh mục cần câu/mồi câu lấy qua Fishing API, kiểm tra tiền và số lượng khi mua, UI cửa hàng (mở từ nút trong hub) | Định nghĩa trang bị (thuộc `fishing`), số dư ví và đồ sở hữu của người chơi (tạm giữ ở `app/shop_bridge.gd` tới khi có `inventory`) |
| `save` | Ghi/đọc snapshot có phiên bản | Giữ tham chiếu tới node đang chạy hoặc tự điều khiển gameplay |

### Quy tắc quyền sở hữu trang bị

`fishing` định nghĩa loại cần, mồi, dây và các chỉ số/tác dụng. `inventory` lưu người chơi sở hữu bao nhiêu và đang chọn món nào. Khi bắt đầu câu, `fishing` nhận ID trang bị đã chọn và gọi API inventory để xác nhận/tiêu thụ mồi. Không chép lại chỉ số trang bị vào inventory.

`player` định nghĩa cách tóc/quần áo được lắp lên nhân vật và lưu ngoại hình đang mặc. `inventory` xác nhận món thời trang đã được mở khóa. UI chỉ gửi yêu cầu đổi món; không tự sửa trực tiếp profile.

## API giữa các module

Mỗi module công khai một façade `api.gd`. Chỉ gọi API công khai; không `preload()` hoặc truy cập đường dẫn node script nội bộ của module khác. Query/command là hàm; việc hoàn tất hoặc thay đổi là signal có kiểu dữ liệu rõ ràng.

### API tiêu biểu

| API | Hàm/lệnh mẫu | Signal/sự kiện mẫu |
|---|---|---|
| Maps | `load_map(map_id)`, `get_spawn_point()`, `get_fishing_spot(spot_id)` | `map_loaded(map_id)`, `exit_requested(exit_id)` |
| Fishing | `start_cast(request)`, `set_reel_input(is_pressed)`, `cancel_fishing()` | `bite_detected`, `catch_completed(catch_record)`, `fishing_failed(reason)` |
| Player | `set_move_input(vector)`, `set_fishing_state(state)`, `set_appearance(appearance)`, `get_public_state()` | `position_changed`, `interaction_requested(target_id)`, `appearance_changed` |
| Input | `set_ui_movement_input(vector)` | `world_tap(screen_position)`, `movement_input_changed(vector)` |
| UI | `set_near_fishing_spot(bool)`, `set_fishing_state(state, message)`, `set_hub_context(map_info, fishing_spot, fish_catalog)` | `action_pressed`, `movement_input_changed(vector)` |
| Fish | `get_fish_for_spot(spot_id)`, `choose_fish(spot_id)` | `fish_choice_ready(fish_id)` nếu chọn bất đồng bộ |
| Shop | `set_fishing_api(api)`, `get_catalog(category)`, `get_item(item_id)`, `buy_item(item_id, quantity, gold, inventory)` | `item_purchased(item_id, quantity, remaining_gold)`, `purchase_failed(reason)` |
| Inventory | `has_item(item_id, count)`, `consume_item(item_id, count)`, `add_catch(record)` | `inventory_changed`, `item_consumption_failed(item_id)` |
| Progression | `record_event(event)` | `quest_updated`, `map_unlocked(map_id)`, `reward_granted(reward)` |

Tên hàm là hợp đồng thiết kế; khi triển khai có thể đổi chi tiết chữ ký nhưng phải giữ trách nhiệm và kiểu dữ liệu ổn định.

### Ví dụ một lần câu cá

1. Map API cung cấp `spot_id`, vị trí câu và `fish_table_id`; map không tự bắt đầu cơ chế câu.
2. Player API cung cấp vị trí/hướng nhân vật để xác định điểm quăng.
3. Fishing API nhận `FishingRequest` gồm `map_id`, `spot_id`, `rod_id`, `bait_id` và `line_id`.
4. Fishing xác nhận vật phẩm cần thiết qua Inventory API và yêu cầu Fish API chọn loài từ bảng cá của điểm đó.
5. Fishing tự chạy state machine câu cá. Khi có kết quả, phát `catch_completed(CatchRecord)`.
6. GameRoot nối sự kiện đó tới Inventory, Progression, Save, UI và Audio qua các API tương ứng.

### Vai trò của `GameRoot`

`GameRoot` là nơi lắp ghép: khởi tạo module, truyền các API dependency cần thiết, kết nối signal, tải save và chọn map. Nó không chứa nội dung của từng module. Module có thể gọi trực tiếp **API được inject** của module phụ thuộc, nhưng không tự tìm module bằng singleton hoặc đường dẫn node cố định.

```mermaid
flowchart LR
    Maps[Maps API] -->|spot info| Fishing[Fishing API]
    Player[Player API] -->|vị trí/hướng| Fishing
    Fishing -->|chọn loài| Fish[Fish API]
    Fishing -->|xác nhận mồi| Inventory[Inventory API]
    Fishing -->|catch record| Inventory
    Fishing -->|catch event| Progression[Progression API]
    Progression -->|mở map| Maps
    UI[UI API] -->|command| GameRoot
    GameRoot -->|state/events| UI
    GameRoot -->|wiring| Save[Save API]
    GameRoot -->|wiring| Audio[Audio API]
```

Mũi tên là luồng API/sự kiện, không phải quyền truy cập file nội bộ. Dùng signal để phát sự kiện; dùng API để yêu cầu hành động hoặc đọc dữ liệu.

## Hợp đồng chung cho từng map

Mỗi thư mục map là một gói độc lập và triển khai `map_contract.gd`:

- Khai báo `map_id`, tên hiển thị, scene và điểm xuất hiện.
- Trả thông tin điểm câu theo `spot_id`, gồm vị trí, điều kiện mở và `fish_table_id`.
- Phát yêu cầu rời map theo `exit_id`; maps API kiểm tra mở khóa và thực hiện chuyển map.
- Tự đóng gói mesh, shader, collision và audio riêng của mình; phần hình ảnh runtime không dùng texture asset.
- Không chứa luật câu, inventory hoặc điều khiển player.

`map_tan_thu` là map mở đầu Bến Đò Cây Gạo theo `roadmap_1.md`. `map_ben_tau` là map cảng lớn phát triển về sau, khác với bến đò nhỏ trong map mở đầu; thêm map mới không được yêu cầu sửa fishing core hay player core.

## Module chạy riêng và quy tắc phụ thuộc

1. Mỗi module có `demo.tscn` để mở trực tiếp; dependency bên ngoài được thay bằng mock API nhỏ.
2. Mỗi module chỉ có một chủ sở hữu trạng thái. Ví dụ `fishing` hỏi inventory để dùng mồi, nhưng inventory không lưu state machine câu.
3. Chỉ API công khai được gọi từ bên ngoài module; folder `mechanics/`, `appearance/`, `species/` là nội bộ.
4. Không dùng Autoload hoặc event bus toàn cục để chia sẻ gameplay state. Dependency phải nhìn thấy ở điểm khởi tạo.
5. Không tạo vòng gọi API. Nếu A và B cần điều phối hai chiều, đưa điều phối lên `GameRoot` hoặc tạo contract nhỏ.
6. Module báo lỗi qua kết quả hoặc signal có lý do; không âm thầm sửa trạng thái module khác.
7. Data resource có ID ổn định như `map.map_tan_thu`, `spot.map_tan_thu.pier`, `fish.ro_dong`, `rod.bamboo_basic`.
8. Ví dụ phụ thuộc qua API: `shop` không preload script trang bị của `fishing`; `GameRoot` inject `fishing/api.gd` vào shop qua `set_fishing_api(api)` và shop chỉ đọc danh mục qua `get_equipment_catalog()`/`find_equipment()`.
9. `map_tan_thu` không preload asset của `fish`; `GameRoot` lấy texture qua `Fish API.get_species_sheet("fish.ro_dong")` rồi inject vào map bằng `set_ambient_fish_texture(texture)`.
10. Thêm nội dung mới vào module sở hữu nó: loài mới vào `fish`, cần mới vào `fishing/equipment/rods`, map mới thành thư mục riêng dưới `maps/`.

## Quy ước tên file

- Thư mục/file dùng `snake_case`; class dùng `PascalCase`.
- Mỗi module có một façade API (`api.gd` hoặc `*_module.gd`); khi phát triển đầy đủ, thêm tài liệu `README.md` và `demo.tscn`.
- Dùng ID ổn định trong save, quest và API; không dùng tên hiển thị làm ID.
- Chỉ đặt asset trong `assets/common/` khi nhiều module thực sự cùng sở hữu/sử dụng; còn lại đặt trong module tương ứng.

## Thứ tự triển khai đề xuất

1. Tạo `GameRoot`, contract map và khung API.
2. Tạo `player`, `input` và `maps/map_tan_thu`; chạy riêng từng demo.
3. Tạo `fish` và `fishing`, gồm cần, mồi, dây và một vòng câu hoàn chỉnh.
4. Thêm `inventory`, rồi nối quyền sở hữu trang bị qua API.
5. Thêm `interaction`, `progression` và `ui`.
6. Thêm `save`, `audio`, `settings` và map `map_ben_tau` theo từng yêu cầu.

Đây là thứ tự đề xuất, chưa phải danh sách đã hoàn thành. Chỉ cập nhật `roadmap.md` sau khi từng phần được triển khai thực sự.
