# Báo cáo Tổng quan Phân tích APK: Creatures of the Deep (v3.46)

## 1. Thông tin chung & Cấu trúc gói
- **File đầu vào**: `/storage/emulated/0/Download/apk/CreaturesoftheDeep_3.46.apks` (213 MB)
- **Cấu trúc APKS**:
  - `base.apk` (~193 MB): Chứa `AndroidManifest.xml`, `classes.dex` (~8.6 MB), tài nguyên Unity (`assets/bin/Data/`), và metadata IL2CPP (`assets/bin/Data/Managed/Metadata/global-metadata.dat`, ~10.7 MB).
  - `split_config.arm64_v8a.apk` (~30 MB): Chứa thư viện native cho kiến trúc `arm64-v8a`.
- **Thư viện Native chính** (`split_config.arm64_v8a.apk/lib/arm64-v8a/`):
  - `libunity.so` (~23.0 MB): Unity Engine runtime.
  - `libil2cpp.so` (~66.9 MB): Mã C# của game được biên dịch AOT sang native ARM64.
  - `lib_burst_generated.so` (~53 KB): Mã tối ưu hóa từ Unity Burst Compiler.
  - `libpairipcore.so` (~608 KB): Bảo vệ tính toàn vẹn (Google Play Integrity / Pairip).
  - `libFirebaseCpp*.so`, `libcrashlytics*.so`: Firebase Analytics, Messaging, Crashlytics.

## 2. Game Engine & Phương pháp Dịch ngược
- **Engine**: Unity Engine (IL2CPP backend, `global-metadata.dat` magic `0xfab11baf`, version `39` - không mã hóa).
- **Lưu ý quan trọng về công cụ**: Vì game sử dụng **Unity IL2CPP**, mã nguồn C# gameplay **không nằm trong `classes.dex`** (JADX chỉ thấy phần Java/Android wrapper và Firebase/UnityPlayerActivity). Toàn bộ logic câu cá, AI cá, và minigame nằm trong `libil2cpp.so` kết hợp với bảng ký hiệu `global-metadata.dat`.
- **Phương pháp đã thực hiện**:
  - Giải nén APKS và phân loại thành phần (không chỉnh sửa file gốc).
  - Trích xuất và kiểm tra header `global-metadata.dat` (version 39).
  - Trích xuất 4,306 ký hiệu liên quan đến câu cá (`fishing_symbols.txt`) và phân tích ngữ cảnh bảng chuỗi để xác định chính xác tên class, method, field, coroutine, và state machine.

## 3. Cấu trúc Tài liệu Đầu ra
- [FISHING_LOGIC.md](file:///storage/emulated/0/Download/apk/Creatures_Analysis/FISHING_LOGIC.md): Luồng câu cá, quăng cần, phao, cắn câu, minigame giật cá, thắng/thua và đồng bộ server.
- [FISH_AI.md](file:///storage/emulated/0/Download/apk/Creatures_Analysis/FISH_AI.md): Hành vi AI cá, các trạng thái tiếp cận phao và di chuyển.
- [FORMULAS.md](file:///storage/emulated/0/Download/apk/Creatures_Analysis/FORMULAS.md): Các tham số, biến trạng thái và công thức suy luận/xác minh được.
- [UNRESOLVED.md](file:///storage/emulated/0/Download/apk/Creatures_Analysis/UNRESOLVED.md): Các phần mã máy ARM64 và dữ liệu ScriptableObject chưa thể khôi phục hoàn toàn trong môi trường hiện tại.
