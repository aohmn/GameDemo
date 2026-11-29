# Cân bằng vòng chơi 30 phút đầu

## 1. Mục tiêu
- Trong 30 phút đầu (~60 con cá, chia 50% bán Linh Thạch + 50% hấp thu Tu vi): đủ mua cần đầu tiên và lên 2–3 tầng.
- Không điểm câu/hoạt động nào kiếm Linh Thạch gấp > 3 lần hoạt động khác.

## 2. Bảng giá cá & trang bị (`.tres` đã cân chỉnh)
| Thực thể | Trước | Sau | Ghi chú |
|---|---|---|---|
| Cá Cơm (`price_ca_com`) | base 1 / 50/kg | base 6 / 60/kg | ~8 LT/con |
| Cá Đối (`price_ca_doi`) | base 5 / 80/kg | base 10 / 25/kg | ~19 LT/con |
| Cá Chẽm (`price_ca_chem`) | base 20 / 150/kg | base 18 / 18/kg | ~54 LT/con |
| Cá Mú (`price_ca_mu`) | base 50 / 250/kg | base 25 / 20/kg | ~82 LT/con |
| Cá Chép Linh (`price_ca_chep_linh`) | base 30 / 200/kg | base 16 / 22/kg | ~41 LT/con |
| Cá Trắm Ngọc (`price_ca_tram_ngoc`) | base 60 / 350/kg | base 30 / 28/kg | ~100 LT/con |
| Cần Thanh Trúc (`item_rod_truc_nhiem`) | 200 LT | 200 LT | Cần mua đầu tiên (~6–8 phút) |
| Cần Huyền Thiết (`item_rod_carbon_bien_sau`) | 1500 LT | 750 LT | Nâng cấp phút 20–25 |
| Luyện Thể (`realm_luyen_the`) | [50,75,110...] | [120,180,250,340...] | Lên 2–3 tầng cần 300–550 Tu vi |

## 3. Kết quả mô phỏng headless (`N=60`, `seed=2026`)
| Điểm câu | Thời gian ước tính | Bán 30 con | TB LT/con | Hấp thu 30 con | Tầng đạt |
|---|---|---|---|---|---|
| Cầu Tàu Bến Cảng | ~24.2 phút | 897 LT | 29.9 LT | 570 Tu vi | Tầng 4 (+3 tầng) |
| Hồ Linh Ngư | ~23.2 phút | 1293 LT | 43.1 LT | 1050 Tu vi | Tầng 5 (+4 tầng) |

- Tỷ lệ thu nhập Hồ / Cầu Tàu = **1.44x** (đạt ≤ 3.0x).
