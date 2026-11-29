# presentation/fishing_battle_ui

Màn hình đấu cá riêng (Presentation thuần).

- Lắng nghe `EventBus`: `STATE_CHANGED` (`FIGHT` -> hiện, kết thúc -> ẩn), `FIGHT_UPDATE`, `FISH_CAUGHT`, `FISH_ESCAPED`.
- Gọi `FishingAPI`: `set_rod_steer_vector(Vector2)` cho joystick 8 hướng; `set_rod_steer(float)` vẫn được giữ để tương thích ngược; `set_drag(float)`.
- Joystick hỗ trợ bốn hướng chính và bốn hướng chéo; chạm nhanh vẫn kích hoạt twitch riêng.
- Chạy độc lập: `presentation/fishing_battle_ui/scenes/dev.tscn`.
