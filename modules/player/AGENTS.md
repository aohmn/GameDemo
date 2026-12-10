# PLAYER — HỒ SƠ VÀ TIẾN TRÌNH NGƯỜI CHƠI

## Trách nhiệm
- Sở hữu hồ sơ hiển thị của người chơi.
- Sở hữu ví và các đơn vị tiền tệ.
- Các giai đoạn sau mở rộng XP, cấp độ, phần thưởng, giao dịch và cửa hàng.
- Cung cấp snapshot dữ liệu qua PlayerAPI để SaveService điều phối lưu/tải.

## Không phụ trách
- Vị trí, transform, di chuyển và spawn nhân vật trên đảo: BASE sở hữu.
- Điều khiển nhân vật: CONTROL sở hữu.
- Trang bị câu cá: ROD sở hữu.
- Bộ sưu tập cá: COLLECTION sở hữu.
- Ghi file save trực tiếp: SaveService sở hữu IO.

## Public API
File: `api/player_api.gd`
- `initialize(config: PlayerConfig) -> bool`
- `get_display_name() -> String`
- `set_display_name(value: String) -> bool`
- `get_balance(currency_id: StringName) -> int`
- `add_currency(currency_id: StringName, amount: int) -> bool`
- `spend_currency(currency_id: StringName, amount: int) -> bool`
- `get_profile_snapshot() -> Dictionary`
- `get_wallet_snapshot() -> Dictionary`
- Signals: `profile_changed(display_name)`, `wallet_changed(currency_id, new_balance)`

## Cấu trúc
- `api/player_api.gd`: facade công khai.
- `core/player_profile.gd`: dữ liệu hồ sơ.
- `core/wallet.gd`: số dư và giao dịch cộng/trừ cơ bản.
- `data/player_config.gd`, `data/player_config.tres`: cấu hình mặc định.

## Quy tắc
- Module khác chỉ gọi PlayerAPI; không truy cập core nội bộ.
- Currency ID là StringName ổn định; amount phải dương.
- Không cho phép chi tiêu vượt số dư.
- Snapshot là bản sao, consumer không được sửa ngược trạng thái.
- Mỗi file GDScript tối đa 149 dòng.
- Chưa triển khai save/load trong lát cắt này; không đánh dấu roadmap hoàn tất trước khi kiểm tra Android.
