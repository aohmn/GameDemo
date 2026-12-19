# Roadmap 1 — Map mở đầu: Bến Đò Cây Gạo

> Đây là thiết kế map mở đầu và màn hình tải vào map. Prototype Godot hiện có scene tải, map 3D cơ bản, nhân vật pixel và vòng câu đầu. Hình trong `design/` là mockup định hướng; scene runtime đang dùng khối 3D đơn giản.

## 1. Thông tin map

- **ID module:** `map_tan_thu`
- **Tên hiển thị:** Bến Đò Cây Gạo
- **Bối cảnh:** làng quê đồng bằng Bắc Bộ ven sông, vào buổi sớm.
- **Vai trò:** khu vực đầu tiên để người chơi học di chuyển, tương tác và câu cá.
- **Thời lượng mở đầu:** lần câu đầu trong 1–2 phút; có khoảng 8–12 phút nội dung khám phá.
- **Góc nhìn:** map môi trường 3D xiên orthographic; nhân vật, cá, phao và UI là pixel art 2D sắc nét.

Phong cách Việt được thể hiện bằng bố cục làng ven sông và vật liệu đời thường: cổng gạch, lũy tre, sân đình, giếng làng, mái ngói đỏ, cây gạo nở hoa đỏ cạnh bến đò, thuyền nan, ruộng lúa và ao sen. Giữ bối cảnh nhất quán với miền Bắc; không trộn nhà sàn, dừa nước, ghe miền Tây hoặc kiến trúc miền Trung vào map này.

## 2. Màn hình tải vào game

Màn hình này xuất hiện khi chuyển từ khởi động game hoặc menu vào `map_tan_thu`. Đây là màn hình tải ngắn, không phải menu chính.

### Bố cục hình ảnh

- Nền toàn màn hình là tranh pixel art độ phân giải cao nhìn xiên ra bến sông lúc bình minh.
- Hậu cảnh: lũy tre và ruộng lúa; bên trái có mái đình ngói đỏ; cây gạo nở hoa đỏ đứng cạnh bến, phía xa là bờ bên kia phẳng thoáng.
- Trung cảnh: sông màu xanh ngọc, bến đò gỗ, thuyền nan buộc dây, vài lá sen và gợn cá.
- Tiền cảnh: người câu cá đang cầm cần, giỏ tre và chiếc nón đặt cạnh cọc bến. Silhouette nhân vật không che tên map hay thanh tải.
- Dùng viền pixel và bảng màu giấy dó, xanh tre, đỏ ngói, vàng nắng. Không dùng chữ Hán trang trí hoặc biểu tượng văn hóa sai bối cảnh.

### Giao diện tải

- Nhãn nhỏ phía trên: `ĐỊA ĐIỂM 01`.
- Tên lớn: `BẾN ĐÒ CÂY GẠO`.
- Dòng mô tả: `Một sớm yên bình bên dòng sông quê.`
- Phía dưới là thanh tiến trình có nhãn `Đang chuẩn bị bến câu…`; thanh nhận tiến trình tải thật, không chạy giả đến 100%.
- Mẹo luân phiên ở cạnh dưới: `Chạm vào lối đi để di chuyển.` / `Khi phao chìm, chạm nút kéo cần.`
- UI nằm trong vùng an toàn của điện thoại, co giãn ở dọc/ngang. Nền sau chữ đủ tối hoặc có tấm giấy mờ để luôn dễ đọc.
- Khi tải xong, hiện `Bến đò đã sẵn sàng` trong chốc lát rồi chuyển vào map. Nếu tải thất bại, hiện nút thử lại ngay trên màn hình, không dùng hộp thoại hệ thống.

Mockup: [design/loading_screen.svg](design/loading_screen.svg).

## 3. Bố cục map

Map là một đoạn làng nhỏ có lối đi thành vòng. Người chơi xuất hiện ở cổng làng, đi qua giếng và sân đình để tới bến câu đầu tiên. Nhánh phụ dẫn tới ao sen; đường bờ đê và chiếc cầu gỗ cũ gợi hướng sang khu kế tiếp.

```text
                              BẮC
┌─────────────────────────────────────────────────────┐
│ BỜ SÔNG ĐỐI DIỆN        DÒNG SÔNG QUÊ                │
│ Bãi cỏ, thuyền nan  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ │
│                       BẾN ĐÒ — ĐIỂM CÂU 1            │
├────────────────────── LỐI BỜ SÔNG ──────────────────┤
│ Lũy tre       Sân đình                 Ao sen — P2    │
│               Giếng làng               Bờ cỏ thấp    │
│ Nhà mái ngói  Đường làng ─────────── Bờ đê — P3*    │
├─────────────────────────────────────────────────────┤
│ Cổng làng / điểm xuất hiện       Cầu gỗ → map sau   │
└─────────────────────────────────────────────────────┘
                              NAM

P1: bến đò, mở ngay. P2: ao sen, mở sau lần bắt đầu tiên. P3: bờ đê,
mở khi hoàn thành mục tiêu map. Lối sang map sau vẫn đóng trong phần mở đầu.
```

### Khu vực và điểm nhận diện

| Khu vực | Nội dung | Vai trò gameplay |
|---|---|---|
| Cổng làng | Trụ gạch thấp, cánh gỗ, lũy tre và biển tên làng | Điểm xuất hiện, chỉ đường tới bến |
| Giếng làng | Giếng đá, gà và chum nước cạnh sân | Landmark giúp định hướng, không chặn đường |
| Sân đình | Đình mái ngói, ghế đá, bảng tin và lối lát gạch | NPC trao cần câu, nhiệm vụ đầu tiên |
| Bến Đò Cây Gạo | Cây gạo tán rộng, cọc buộc thuyền, ván gỗ, giỏ tre, mái chèo | Điểm câu đầu tiên; mặt sàn đủ rộng cho thao tác mobile |
| Ao sen | Ao nhỏ cạnh ruộng, lá sen và cầu ván thấp | Điểm câu thứ hai, mở sau lần bắt đầu tiên |
| Bờ đê | Đường đất cao nhìn ra sông và ruộng | Điểm câu thứ ba, mở sau mục tiêu đầu; dẫn mắt tới map sau |

Đường đi phải có va chạm dễ hiểu, tránh bụi cây đặt lên lối. Landmark có chiều cao khác nhau để map 3D dễ đọc; vật trang trí nhỏ không che sprite hoặc phao.

## 4. Luồng chơi đầu tiên

1. Người chơi xuất hiện dưới cổng làng; một chỉ dẫn ngắn yêu cầu chạm vào đường đất để đi tới sân đình.
2. NPC ngư dân ở sân đình tặng cần tre cơ bản và mồi giun. Không có hộp thoại dài.
3. Lối lát gạch và cọc buộc thuyền dẫn tới bến. Chỉ dẫn giải thích cách quăng cần.
4. Người chơi bắt cá rô đồng ở bến đò. Tín hiệu cá cắn gồm phao chìm, vòng nước và âm thanh tùy chọn.
5. Kết quả hiện hình cá, tên và mục mới trong sổ cá; lỗi thao tác không lấy mất cần hoặc mồi hiếm.
6. NPC mở lối tới ao sen để tìm cá diếc. Hoàn thành mục tiêu đầu sẽ mở bờ đê và cho thấy lối sang map kế tiếp.

## 5. Điểm câu và cá

| ID điểm câu | Khu vực | Điều kiện | Loài cá tiêu biểu |
|---|---|---|---|
| `spot.map_tan_thu.ben_do` | Bến đò | Mở ngay | Cá rô đồng, cá diếc |
| `spot.map_tan_thu.ao_sen` | Ao sen | Bắt được con đầu tiên | Cá diếc, cá chép nhỏ |
| `spot.map_tan_thu.bo_de` | Bờ đê | Hoàn thành mục tiêu map | Cá trê nhỏ, cá chép |

Map chỉ cung cấp ID điểm câu, vị trí, điều kiện mở và `fish_table_id`. Cơ chế câu nằm trong module `fishing`; dữ liệu loài cá nằm trong module `fish`.

## 6. Màu sắc, chi tiết và âm thanh

- **Bảng màu:** xanh tre, xanh nước sông, vàng rơm, nâu đất, đỏ gạch và kem giấy dó.
- **Kiến trúc:** đình làng mái ngói cong vừa phải, nhà gỗ/mái ngói thấp, cổng gạch và bờ đất; tránh phóng đại thành cung điện hoặc chùa lớn.
- **Đạo cụ:** thuyền nan, lờ bắt cá, rổ tre, gáo múc nước, chum sành, mái chèo, vó bè nhỏ, dây phơi lưới và bó rơm.
- **Chuyển động nền:** tre lay nhẹ, khói bếp mỏng, gợn sông, lá sen rung và chim bay xa. Giữ ít hiệu ứng động để điện thoại không nóng hoặc hao pin.
- **Âm thanh:** tiếng mái chèo, nước vỗ mạn thuyền, chim sẻ, gà gáy xa và gió qua lũy tre. Âm thanh ngắn, dịu; mọi âm thanh và rung đều có thể tắt.

Mockup bố cục: [design/map1_overview.svg](design/map1_overview.svg).

## 7. Phạm vi prototype và phần tiếp theo

- Đã dựng màn hình tải, scene map `module/maps/map_tan_thu/map.tscn`, player pixel billboard và điểm câu bến đò.
- Player hiện dùng sprite sheet 64 frame xuất từ Sprite Studio 3.0: idle 4, walk 6 và fishing 6 frame cho mỗi hướng `S/E/N/W`; state chờ phao/cá cắn đổi sang tư thế cầm cần.
- Map runtime dựng bằng mesh và shader; texture asset chỉ dùng cho player, động vật và UI.
- Điều khiển gameplay chỉ dùng cảm ứng: joystick ảo bên trái, chạm mặt đất để đi tới điểm và nút câu/kéo cần lớn ở góc phải dưới.
- Vòng câu hiện tại là prototype: chờ phao, kéo cần và nhận tên cá; chưa có animation dây câu hoặc hệ thống trang bị.
- Cần chạy trong Godot 4.8 để kiểm tra import PNG/SVG, animation player, bố cục màn hình, camera và va chạm trên thiết bị thật.
- Các bước kế tiếp: thêm va chạm/đường đi hoàn chỉnh, NPC tương tác, tài nguyên cần/mồi/dây, ao sen câu được, lưu game và export Android.
