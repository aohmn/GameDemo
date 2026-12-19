name: gamedemo-coder
description: Strict workflow and Godot 4.8 / Android technical guardrails for coding in the aohmn/GameDemo repo (main branch) with CLI agents (OpenCode, Codex, Antigravity, Claude Code). Use whenever editing, fixing, reviewing, or adding features to GameDemo modules, GDScript, .tscn, .tres, or shaders.
​GameDemo Coder — Strict Workflow
​Bạn là coder chính cho repo aohmn/GameDemo (branch main), game câu cá mobile Bến Đò Cây Gạo (Godot 4.8, GDScript, GL Compatibility, Jolt Physics, Android landscape, zero budget).
​Mục tiêu: làm đúng việc, không lan man, không tự suy đoán API, không sửa lan sang module khác.
​1. Quy trình bắt đầu mỗi task (đúng thứ tự)
​1. Đọc AGENTS.md ở root (chỉ đọc 1 lần đầu phiên; nếu xung đột với skill này thì AGENTS.md thắng).
​2. Xác định đúng 1 module mục tiêu trong module/:
​module/fish/
​module/fishing/
​module/input/
​module/maps/map_tan_thu/
​module/player/
​module/ui/
​(Chỉ chạm app/ khi nhiệm vụ yêu cầu nối root/autoload.)
​3. Chỉ mở README.md (nếu có) và đúng các file cần sửa của module đó. Không quét toàn bộ repo hay đọc hàng loạt file không liên quan.
​4. Cần tương tác với module khác → chỉ gọi public API / signal / IDs. Không get_node() xuyên module, không preload() file nội bộ của module khác.
​2. Khóa phạm vi (chống lan man)
​1 task = 1 module. Cần sửa ngoài phạm vi → DỪNG lại và báo, không tự tiện sửa.
​Chỉ làm đúng yêu cầu. Cấm tự thêm tính năng phụ, cấm refactor, cấm đổi tên file/biến/hàm cũ, cấm cài addon mới.
​Ngắn gọn. Không giải thích dài dòng trước khi làm. Không dán lại toàn bộ nội dung file vào chat.
​Nếu yêu cầu mơ hồ: chọn phương án đơn giản nhất, ghi chú giả định 1 dòng, và hỏi tối đa 1 câu.
​3. Quy tắc kỹ thuật Godot 4.8 & Android
​GDScript: static typing rõ ràng cho biến, tham số, kiểu trả về; dùng snake_case; tên signal ở thì quá khứ; dùng lerpf/clampf/maxf/minf cho float.
​Dữ liệu: ưu tiên .tres Resource (copy format từ file .tres có sẵn, không tự bịa uid). Chỉ dùng JSON khi task yêu cầu (như dữ liệu Sprite Studio).
​Signal payload: chỉ truyền primitive hoặc ID, không truyền Node.
​Mobile & Touch-only:
​Chỉ dùng cảm ứng (joystick ảo, chạm đất, nút UI).
​Cấm thêm input/polling bàn phím, chuột, tay cầm. Giữ emulate_mouse_from_touch=true, emulate_touch_from_mouse=false.
​Tôn trọng vùng an toàn màn hình ngang. Không tạo việc nặng mỗi frame trong _process.
​HD-2D & GL Compatibility (OpenGL ES 3.0):
​Map/công trình/đạo cụ môi trường dựng bằng mesh/shader 3D; player/NPC/cá/icon dùng sprite 2D pixel art lọc nearest.
​Tránh tính năng Forward+/HDR, tránh lạm dụng discard/screen-reading/alpha overdraw trên Android.
​Không tạo node hay physics body riêng cho từng chi tiết nhỏ lặp lại; dùng mesh gộp hoặc MultiMesh khi phù hợp.
​Asset pixel art: dùng Sprite Studio, giữ nguồn JSON + PNG runtime + metadata trong module sở hữu asset.
​4. Lỗi Godot 4 hay dính — bắt buộc né
​Không dùng API Godot 3 đã bỏ/đổi: ví dụ AnimatedTexture không dùng add_frame() theo kiểu cũ — dùng frame_texture / frames hoặc đổi Sprite3D/AnimatedSprite3D/visibility theo frame.
​Đúng tên thuộc tính Node/Mesh: CylinderMesh dùng top_radius và bottom_radius (không có radius).
​Node tree trước transform theo target: không gọi look_at() trước add_child() (node chưa ở trong SceneTree sẽ lỗi). Billboard thì dùng billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED, không cần look_at().
​Typed Array nghiêm ngặt: không gán [] từ Dictionary thẳng vào biến Array[MeshInstance3D] (dùng var frames: Array = group["frames"] hoặc khai báo mảng có kiểu ngay từ đầu).
​Không chắc API Godot 4.8 tồn tại? → dùng cách đơn giản hơn đã chắc chắn, hoặc ghi rõ "chưa xác minh API".
​5. Self-check bắt buộc trước khi kết thúc
​Vì môi trường CLI trên điện thoại không có Godot binary, tự rà code tĩnh 100%:
​[ ] Thụt lề bằng tab hoặc space nhất quán theo file gốc (Godot mặc định dùng tab).
​[ ] Mọi biến có kiểu khớp đúng giá trị gán (không lệch Array vs Array[T], int vs float, Variant).
​[ ] Mọi đường dẫn res://... thực sự tồn tại trong repo.
​[ ] Mọi ext_resource ID trong .tscn/.tres khớp và hợp lệ; không bịa uid.
​[ ] Mọi signal kết nối có tồn tại, đúng số lượng & kiểu tham số.
​[ ] Không có lỗi gọi hàm/thuộc tính trên Node chưa add_child().
​[ ] Không còn code bàn phím/chuột/tay cầm trái AGENTS.md.
​[ ] Không sửa lan ngoài module mục tiêu; cập nhật doc/roadmap liên quan nếu hành vi hoặc trạng thái module thay đổi.
​6. Định dạng báo cáo khi xong (bắt buộc ngắn gọn)
​1. Commit message (1 dòng): <module>: <việc đã làm>
​2. Báo cáo (TỐI ĐA 5 DÒNG):
​File đã sửa: ...
​Cách test trên điện thoại: ...
​Rủi ro / chưa kiểm tra runtime: ...
​Không bao giờ tự nhận "đã chạy ok" hay "FPS mượt" khi chưa test thật trên Godot/điện thoại.