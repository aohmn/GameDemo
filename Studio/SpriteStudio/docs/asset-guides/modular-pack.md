# Modular 2.5D rigs and Godot packs

## Paper-doll / modular slot design

Gắn `slot` lên xương/layer để mô tả nhóm trang phục trong source JSON. Giữ chung canvas, anchor, thứ tự frame và clip để các phần lắp đúng. Thứ tự `z` gợi ý: cape/back_hair → base_body → pants → boots → shirt → armor → hair → hat → weapon/shield → fx. Chỉ `base_body` bật `groundShadow`.

Khi cần rig 2.5D nhiều góc, dùng `rig-build.mjs` với blueprint và parts; AI xuất atlas, rig metadata, script/scene Godot cùng PNG preview clip. Với asset sprite-sheet thường, dùng `sprite-ai.mjs build` để tạo Godot pack và GIF preview.

`slot` là metadata thiết kế; không có luồng xuất slot riêng trong lệnh bàn giao mặc định.
