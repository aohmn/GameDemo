# Logic Câu Cá Chi Tiết (Fishing Logic)

Tài liệu này tổng hợp từ các ký hiệu class, method và field xác minh được trong `global-metadata.dat` (v39) của `CreaturesoftheDeep_3.46.apks`.

## 1. Các thành phần chính (Core Classes)
- **Quản lý chung & UI**: `FishingGame` (`CheckGameStatus`, `tensionText`, `fatigueText`, `progressText`, `startButton`, `pullButton`, `linkTension`, `fishStrength`, `fishFatigue`, `progressCatch`, `isGameActive`, `isPulling`).
- **Phao & Cần câu**: `FishingFloat` (`FloatCurrentPosition`, `HasFishingFloat`, `CastLine`, `Rollback`, `_OnRodsDepleted`), `FishingLine` / `FishingLineV2` / `FishingLineSO`, `RodBrokenHandler`, `RodTip`, `RodToHookedObjectAngle`.
- **Tham số Hooking**: `HookingParams` (`KillTimer`, `FloatStationaryTimer`, `FloatMovingTimer`, `CurrentStateTimer`, `CatchTime`, `HasBody`, `Catched`).
- **Chiến đấu & Minigame**: `FishingAreaObjectFishFight`, `FishingAreaObjectFishFight_1`, `FishingAreaObjectFishFight_2`, `FishFightMinigame0`, `FishFightMinigame1`, `FishFightMinigame3`, `FishFightMinigame3_Circle`, `FishFightMinigame4`, `FishFightMinigame4_Circle`, `FishFightParams`, `FishFightSetupSO`.

## 2. Luồng hoạt động (State Flow)
1. **Quăng cần (Casting)**:
   - `FishingFloat.CastLine` sử dụng tween (`m_pTweenCansting`) để đưa phao từ vị trí bắt đầu (`m_vHitTargetStart`) đến điểm rơi (`m_vEndThrowPosition` trong `ThrowUpdate`).
   - Nếu hết độ bền cần, kích hoạt `_OnRodsDepleted` / `RodBrokenHandler`.
2. **Chờ cá & Cắn câu (Waiting & Hooking)**:
   - Cá tiếp cận phao thông qua `UpdateStateInterestedSequence`.
   - `HookingParams` theo dõi thời gian: `FloatStationaryTimer`, `FloatMovingTimer`, `CurrentStateTimer`, và `KillTimer`.
   - Khi cá cắn câu (`BiteFish` / `HookFishingAreaObject`), góc giữa cần và vật thể được tính qua `RodToHookedObjectAngle`.
3. **Minigame Giật Cá (Fish Fight Minigame)**:
   - Hệ thống hỗ trợ nhiều biến thể minigame: `FishFightMinigame0`, `FishFightMinigame1`, `FishFightMinigame3` (`_Circle`), `FishFightMinigame4` (`_Circle`).
   - Người chơi giữ/nhả để điều chỉnh kim (`_MeterMarker` / `CurrentMeter`) nằm trong vùng tối ưu (`BestSpotRange`, `BestSpotScaleCurrent`, `PerfectSize`, `IsPerfect`, `get_IsSubPerfect`).
   - Nếu vượt ngưỡng nguy hiểm, kích hoạt nhấp nháy cảnh báo đứt dây (`CriticalBreakBlink`) hoặc cá thoát (`CriticalEscapeBlink`).
4. **Kết thúc: Bắt được (Catch) hoặc Thoát (Escape)**:
   - **Thắng**: `EvCatchFishSuccess`, `CatchedFishingObject`, `FishCatched`, `CatchHapticFX`.
   - **Thua / Thoát**: `FishEscape`, `m_bTakeFailed`, `bShowFXBroken` (đứt dây/gãy cần).
   - **Đồng bộ Server**: `FishingAreaObjectFishFight.ServerFightResult` gửi/nhận kết quả qua `EvServerFightResultSuccess` và `EvServerFightResultFailed`.
