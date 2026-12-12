# ROADMAP_MAP — BẢN ĐỒ VÀ KHÁM PHÁ

Phạm vi: vùng biển, địa danh, bóng cá, lựa chọn điểm câu, mở khóa, bản đồ tổng quan. SHIP sở hữu thuyền và chuyển động; CONTROL sở hữu joystick và camera điều khiển.
Không phụ trách: đấu cá (FISHING), loài cá (FISH), ngày đêm/thời tiết (WORLD).
Kiểu bản đồ: mỗi vùng là biển mở quanh một đảo, tự do lái thuyền. 3D stud-voxel, camera cố định theo thuyền, màn ngang. Mood biển tham chiếu cảm giác nhìn biển của Creatures of the Deep; toàn bộ hình khối, shader và hiệu ứng là thiết kế procedural nguyên bản.

## Vùng 1: Đảo Nắng (400x400 m, đảo giữa bán kính 60 m)
| ID | Địa danh | Vị trí | Đặc điểm |
| harbor | Bến Cảng | Nam | điểm xuất phát, bán cá, cửa hàng |
| lagoon | Phá Xanh | Đông | nước nông, cá nhỏ |
| coral | Rạn San Hô | Đông Nam | cá màu |
| kelp | Rừng Tảo | Tây | cá ẩn nấp |
| rocks | Bãi Đá | Bắc | cá khỏe |
| drift | Đám Rác Trôi | Đông Bắc | câu được chai, rương |
| wreck | Xác Tàu | Tây Nam | cá hiếm, đồ cổ |
| abyss | Vực Xanh | Tây Bắc | cá lớn |

## Luật chung
- Thuyền do public scene/API SHIP di chuyển với tốc độ tối đa 8 m/s. CONTROL cung cấp joystick 360°; MAP chỉ sở hữu vùng biển, địa danh và marker. Nút lớn bên phải thả câu ở bất cứ đâu trên nước.
- 10 bóng cá voxel tối chuyển động quanh các điểm câu; không dùng asset ngoài.
- Nước nông turquoise trong 25 m tính từ bờ, chuyển mềm qua mid/deep; bờ noise không đều, có cát/đá mờ dưới nước, caustic chậm, hai dải foam vuông nhịp theo bờ và glint nắng dạng ô vuông.
- Foam trắng dạng khối chạy dọc bờ đảo; wake gồm các khối foam nhỏ mờ dần trong 1.5 giây.
- Lagoon và abyss dùng vùng màu của shader nước, không dùng đĩa phẳng riêng.
- Thả trong 6 m quanh bóng: cá cắn sau 2-5 giây. Chỗ khác: 8-15 giây.
- Mỗi địa danh có bảng cá riêng theo ID, chia ngày/đêm.
- Cá quái chỉ ra ban đêm, đổi chỗ giữa rocks, wreck, abyss.
- Địa danh chưa ghé hiện "???" trên bản đồ.
- Vùng 2 giá 500 xu, vùng 3 giá 2000 xu + thuyền cấp 2. Chỉ nạp 1 vùng.
- Khi chưa có WORLD/PLAYER: luôn là ban ngày, chỉ mở vùng 1.
- Dữ liệu vùng và địa danh để trong .tres.

## Checklist
- [ ] MAP-01. Mặt biển, đảo, thuyền, joystick, camera, ranh giới.
- [ ] MAP-02. Resource vùng và địa danh, đặt 8 địa danh.
- [ ] MAP-03. Bóng cá, bọt nước, thả câu qua Fishing API.
- [ ] MAP-04. Trang trí từng địa danh bằng voxel.
- [ ] MAP-05. Bản đồ tổng quan, khám phá địa danh.
- [ ] MAP-06. Bảng cá theo địa danh và ngày/đêm.
- [ ] MAP-07. Vị trí cá quái ban đêm.
- [ ] MAP-08. Mở khóa và chuyển vùng.
- [ ] MAP-09. Tối ưu cho Android.

- Đã tích hợp public scene `ShipVessel` vào MAP: thuyền xuất phát tại Bến Cảng; SHIP xử lý chuyển động, CONTROL xử lý joystick/camera; MAP tạo collision cho đảo và ranh giới biển. Chưa kiểm tra Android nên MAP-01 vẫn giữ [ ].
- Thêm nút `VỀ ĐẢO` trong MAP, mở public scene BASE; hoàn thiện luồng scene hai chiều ở mức code. Chưa kiểm tra trên Android nên checklist giữ [ ].
- Bổ sung trang trí procedural riêng cho 8 địa danh: bến gỗ, phá nước nông, cụm san hô, rừng tảo, bãi đá, vật trôi, xác tàu và vực sâu. MAP-04 vẫn chờ chủ dự án kiểm tra trên Android.
- Nâng cấp shader đại dương: palette deep/mid/shallow mới, vùng nông 25 m có bờ nhiễu, cát/đá procedural, caustic chậm, hai dải foam và glint vuông. Chưa xác minh trên Android; các ripple rings theo vị trí boat/bobber/fish/cast đang chờ public position signals từ SHIP và FISHING, không dùng polling hoặc truy cập node tree liên module.

- Nút `VỀ ĐẢO` chuyển về `res://scenes/game_root.tscn` thay vì mở trực tiếp BASE, giữ GameRoot làm composition root và tái lập trạng thái BASE/SHIP. Chưa kiểm tra runtime/Android.
