# Hành vi và AI Cá (Fish AI)

## 1. Các class & thành phần AI xác minh được
- `FishAI`:
  - `UpdateTarget`: Cập nhật mục tiêu di chuyển của cá.
  - `UpdateDistanceTarget`: Cập nhật khoảng cách tới mục tiêu (`m_DistanceTarget`).
- `FishDistributor`: Phân phối cá trong `FishingArea` (`FishingAreaGetDailyFish`, `SpawnLane`, `IsFromBait`, `IsInDeepWater`, `IsDiving`).
- **Trạng thái hành vi quanh phao** (`TreasureIslandFishingAreaFishingObject*`):
  - `TreasureIslandFishingAreaFishingObjectIdle`: Trạng thái bơi tự do / chờ.
  - `TreasureIslandFishingAreaFishingObjectCircle`: Cá bơi vòng quanh phao để thăm dò.
  - `TreasureIslandFishingAreaFishingObjectStationaryFloat`: Tương tác khi phao đứng yên.
  - `TreasureIslandFishingAreaFishingObjectSlowPullFloat`: Kéo nhẹ phao (nhá mồi).
  - `UpdateStateInterestedSequence`: Coroutine xử lý quá trình cá chú ý và tiếp cận phao.

## 2. Cơ chế Bơi & Xuất hiện (Suy luận từ tên ký hiệu)
- `swimProfiles`: Hồ sơ kiểu bơi của từng loài cá.
- `FishEntryTrajectory`, `FishEntryTimeScale`, `FishEntryBubbles`: Quỹ đạo và hiệu ứng bong bóng khi cá xuất hiện/tiếp cận.
- `FishFinder` (`_FFActiveFlock`, `_FFDifficulty`, `m_fishFinderSchools`): Hệ thống dò đàn cá theo độ khó (`difficulty`).
