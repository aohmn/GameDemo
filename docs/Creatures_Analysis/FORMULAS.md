# Công thức và Thông số (Formulas & Parameters)

## 1. Các biến & tham số xác minh được trong Metadata
### A. Tham số Hooking (`HookingParams`)
- `KillTimer`: Thời gian tối đa trước khi cá bỏ đi/biến mất.
- `FloatStationaryTimer` / `FloatMovingTimer`: Bộ đếm thời gian phao đứng yên hoặc di chuyển.
- `CurrentStateTimer`: Thời gian trong trạng thái hiện tại.
- `CatchTime`: Thời điểm/thời lượng bắt cá.

### B. Tham số Minigame (`FishFightParams` & `FishingGame`)
- **Thanh đo & Vùng tối ưu**:
  - `Meter`, `CurrentMeter`, `get_MeterSpeed`: Vị trí và tốc độ kim trên thanh đo.
  - `BestSpotRange`, `BestSpotScaleCurrent`, `PerfectSize`, `BestStopWidthScale`: Kích thước vùng bắt cá và vùng Perfect.
  - `BestSpotScaleWaitTime`, `BestSpotScaleTime`, `BestSpotScaleSpeed`, `BestSpotScaleDir`: Tham số co giãn vùng tối ưu theo thời gian.
  - `BestSpotMoveWaitTime`, `BestSpotMoveTime`, `BestSpotMoveSpeed`, `BestSpotMoveDir`: Tham số di chuyển vùng tối ưu.
- **Lực căng & Thể lực (`FishingGame`)**:
  - `linkTension` (lực căng dây), `fishStrength` (sức mạnh cá), `fishFatigue` (độ mệt/stamina của cá), `progressCatch` (tiến độ kéo cá).
- **Minigame dạng vòng tròn (`FishFightMinigame3_Circle`, `FishFightMinigame4_Circle`)**:
  - `m_MeterMarkerRadius`, `angle_los`, `angle_los_delta`, `angle_cap`, `isInside`.

## 2. Công thức (Suy luận từ cấu trúc biến)
- **Kiểm tra vùng Perfect / SubPerfect**:
  - Dựa trên `IsPerfect` và `get_IsSubPerfect`, hệ thống kiểm tra `CurrentMeter` (hoặc góc `angle_los` trong bản Circle) có nằm trong `BestSpotRange` / `PerfectSize` hay không (`isInside`).
- **Hằng số cụ thể**: Các giá trị số thực tế (float/int) của từng loài cá nằm trong các `ScriptableObject` (`FishFightMinigameSO`, `FishFightSetupSO`, `FishingBaitSO`, `FishingLineSO`) được đóng gói trong `assets/bin/Data/` và chưa trích xuất được giá trị số cụ thể ở bước này.
