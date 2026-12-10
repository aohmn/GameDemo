# ROADMAP_MAP — BẢN ĐỒ VÀ KHÁM PHÁ

Phạm vi: vùng biển, địa danh, bóng cá, lái thuyền, mở khóa, bản đồ tổng quan.
Không phụ trách: đấu cá (FISHING), loài cá (FISH), ngày đêm/thời tiết (WORLD).
Kiểu bản đồ: mỗi vùng là biển mở quanh một đảo, tự do lái thuyền. 3D stud-voxel, camera nghiêng 45°, màn ngang.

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
- Joystick trái lái thuyền, 8 m/s. Nút lớn bên phải thả câu ở bất cứ đâu trên nước.
- Tối đa 8 bóng cá có bọt nước, cỡ nhỏ/vừa/lớn theo cỡ cá.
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
