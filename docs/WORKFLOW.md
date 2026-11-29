# WORKFLOW.md — Luật chung áp dụng mọi việc

1. Đọc `AGENTS.md` trước khi thực hiện.
2. Mỗi việc một commit, không sửa file ngoài phạm vi.
3. Sau khi xong, chạy toàn bộ `tests/headless` và dán đầu ra cùng `git diff --stat` vào báo cáo.
4. File `.gd` ≤ 300 dòng; không dùng texture ảnh; không xóa file khi chưa hỏi.
5. `CHANGELOG.md` cập nhật tối đa 2 dòng.
6. UI chỉ vẽ lại khi có sự kiện, không cập nhật mỗi khung.
7. Việc có hành vi mới phải có test đi kèm.
8. Báo cáo ≤ 15 dòng, ghi rõ mức kiểm tra (0–4); chưa chạy Android thì ghi `"chưa chạy Android"`, không bịa FPS.
