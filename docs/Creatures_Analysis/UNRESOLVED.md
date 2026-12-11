# Phần Chưa Thể Xác Minh (Unresolved)

1. **Mã máy ARM64 trong `libil2cpp.so`**:
   - Môi trường hiện tại không có `Il2CppDumper`, `Ghidra`, hoặc `radare2` (`r2`). Do đó, chưa thể ánh xạ địa chỉ RVA từ `global-metadata.dat` sang hàm ARM64 trong `libil2cpp.so` để đọc chính xác từng phép toán cộng/trừ/nhân/chia trong `Update()` của `FishingGame` và `FishFightMinigame*`.
2. **Dữ liệu số trong `ScriptableObject` (`assets/bin/Data/`)**:
   - Các thông số cân bằng game (tốc độ kim, kích thước vùng Perfect theo từng loài cá, độ bền cần/dây) được serialize trong các file asset nhị phân của Unity (`*SO` như `FishFightSetupSO`, `FishingBaitSO`). Cần công cụ chuyên dụng như `AssetStudio` hoặc `UnityPy` để giải mã các giá trị số cụ thể.
3. **Logic phía Server**:
   - `FishingAreaObjectFishFight.ServerFightResult` (`EvServerFightResultSuccess` / `EvServerFightResultFailed`) cho thấy một phần xác thực kết quả câu cá được xử lý hoặc đối chiếu với server; logic phía server không nằm trong APK.
