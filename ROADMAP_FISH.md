# ROADMAP_FISH — CÁ VÀ AI CÁ

Phạm vi: dữ liệu loài, chỉ số, hành vi đấu, model cá, cá quái.
Không phụ trách: luật đấu (FISHING), bóng cá trên bản đồ (MAP), sổ tay (COLLECTION).

## Vùng 1: Đảo Nắng
Chỉ số cân theo cần cơ bản 10 HP/giây, dây chịu 100. "Kéo" là độ căng tăng mỗi giây.

| ID | Tên | Địa danh | Giờ | Hiếm | cm | HP | Kéo | Kiểu | Giá |
| anchovy | Cá cơm | harbor, lagoon | ngày | thường | 5-15 | 20 | 12 | calm | 3 |
| clownfish | Cá hề | coral | cả ngày | thường | 8-12 | 30 | 15 | calm | 5 |
| squid | Mực lá | harbor, lagoon, drift | đêm | thường | 15-35 | 40 | 18 | runner | 9 |
| rabbitfish | Cá dìa | lagoon, kelp | ngày | thường | 20-35 | 50 | 20 | calm | 10 |
| mackerel | Cá thu | harbor, rocks | cả ngày | thường | 30-50 | 60 | 25 | runner | 12 |
| pufferfish | Cá nóc | lagoon, drift | ngày | ít gặp | 15-40 | 60 | 22 | thrasher | 18 |
| squirrelfish | Cá sơn đá | coral, wreck | đêm | ít gặp | 20-35 | 60 | 25 | thrasher | 22 |
| parrotfish | Cá mó | coral | ngày | ít gặp | 30-70 | 90 | 28 | thrasher | 30 |
| grouper | Cá mú | rocks, kelp, wreck | cả ngày | ít gặp | 40-90 | 120 | 32 | heavy | 45 |
| barracuda | Cá nhồng | rocks, abyss | ngày | hiếm | 60-150 | 140 | 38 | runner | 80 |
| moray | Cá lịch biển | wreck, kelp | đêm | hiếm | 80-150 | 160 | 36 | thrasher | 90 |
| sailfish | Cá cờ | abyss | ngày | hiếm | 180-300 | 220 | 45 | runner | 200 |
| reef_shark | Cá mập rạn | abyss, wreck | đêm | hiếm | 120-200 | 250 | 42 | heavy | 180 |
| old_grouper | Lão Mú Đá | rocks, wreck, abyss | đêm | quái | 250-300 | 600 | 48 | boss | 800 |

## Kiểu đấu
- calm: kéo đều.
- runner: mỗi 4 giây lao 1 giây, kéo x2.
- thrasher: mỗi 2,5 giây giật 0,5 giây, kéo x1,8.
- heavy: kéo đều, HP giảm chậm hơn 20%.
- boss: 3 giai đoạn theo HP: heavy, runner, thrasher.
- Báo trước cú lao/giật 0,5 giây.

## Xuất hiện
- Tỷ trọng: thường 60, ít gặp 30, hiếm 10.
- Bóng nhỏ dưới 30 cm, vừa 30-100 cm, lớn trên 100 cm (theo cỡ bốc được).
- Giá thực = giá x (0,8 đến 1,2) theo cỡ.

## Checklist
- [ ] FISH-01. Resource FishData, nhập anchovy, mackerel, grouper.
- [ ] FISH-02. Fish API: bốc cá theo địa danh và giờ, trả snapshot.
- [ ] FISH-03. Kiểu calm, runner, heavy; signal báo cú lao.
- [ ] FISH-04. Model voxel và bơi dưới nước cho 3 loài đầu.
- [ ] FISH-05. Nhập 10 loài còn lại, kiểu thrasher.
- [ ] FISH-06. Model voxel 10 loài còn lại.
- [ ] FISH-07. Bốc cỡ và tính giá.
- [ ] FISH-08. Lão Mú Đá.
- [ ] FISH-09. Cân bằng tỷ lệ, độ khó, giá.


## Nhật ký

- Đã có FishAPI, tỷ lệ 60/30/10 và model voxel/animation cho cá cơm, cá thu, cá mú; chờ chủ dự án xác nhận Android. Checklist vẫn giữ [ ].
- Hoàn thành ROD-06B: thêm `group` (`&"coastal"`, `&"open_water"`, `&"reef"`) vào profile cá và mở rộng `FishAPI.roll_fish(bait_target_groups, attraction_bonus)` để chọn cá theo trọng số mồi câu. Chưa kiểm tra trên Android; checklist vẫn giữ [ ].
