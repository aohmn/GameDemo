# Art direction cho AI CLI — pixel art có chủ ý

Mục tiêu là hình đọc rõ ở kích thước game, có khối sáng tối và nhịp chuyển động. Checker chỉ đo lỗi; các quyết định thẩm mỹ dưới đây cần AI tự nhìn preview và sửa.

## Trình tự tạo hình

1. **Silhouette:** vẽ một màu, nhận diện được khi thu nhỏ còn 25%. Ưu tiên dáng lớn, đường bao có nhịp; tránh đối xứng máy móc trừ khi thiết kế cần.
2. **Khối chính:** chia hình thành 2–4 mảng lớn. Với cá: thân là khối dài thuôn, đầu/đuôi đọc riêng, vây có hướng; không bắt đầu từ vảy.
3. **Ánh sáng:** chọn một hướng sáng cố định. Mỗi vật liệu có shadow/base/highlight; gom highlight thành cụm, không rắc pixel sáng đều khắp bề mặt.
4. **Điểm nhận diện:** mắt, miệng, hoa văn hoặc phụ kiện chỉ thêm sau khi silhouette và khối màu đã ổn. Chi tiết phải phục vụ nhận diện hoặc chất liệu.
5. **Polish:** chỉnh đường bao, độ dày outline, điểm sáng và các chỗ nối. Xem ở kích thước gốc lẫn phóng nearest-neighbor.

## Cụm pixel và nét sạch

- Tạo cụm có hình dạng rõ; tránh một pixel lẻ nếu không phải điểm nhấn có chủ ý (mắt sáng, sao, giọt nước).
- Dùng bậc chuyển sáng theo mặt phẳng: shadow → base → highlight. Đừng thêm nhiều màu gần nhau để mô phỏng gradient trên pixel art.
- Thay độ dài cạnh theo nhịp có chủ đích (ví dụ 2, 2, 3 pixel), tránh răng cưa ngẫu nhiên 1, 1, 1, 1.
- Outline ưu tiên một tông tối có sắc độ phù hợp; giảm viền ở cạnh bắt sáng và vùng giao nhau để hình không thành sticker.
- Bóng và highlight phải theo thể tích: thân cá sáng trên lưng, tối ở bụng hoặc mặt khuất theo hướng sáng đã chọn; vây có gốc rộng và đầu thuôn.

## Animation mượt

- Giữ canvas, anchor, palette và tỷ lệ cố định. Thay đổi theo cung chuyển động, không dịch toàn hình tùy tiện.
- Walk/swim: có nhịp đuôi/vây trễ sau thân; đầu và thân giữ ổn định hơn đầu mút chuyển động.
- Soi contact sheet cạnh nhau và playback: tìm frame đứng yên, nhấp nháy silhouette, đổi kích thước ngoài ý muốn, pose mất trọng tâm.
- Với loop, kiểm tra frame cuối → frame đầu; phần tiếp xúc nước/đất và bóng không được nhảy.

## Quy trình review

- Chạy `sprite-ai.mjs review ... --json` để biết lề, độ phủ, cụm rời, palette và drift giữa frame.
- Chạy `sprite-check.mjs` để kiểm JSON/schema, palette contrast và landmark.
- Mở PNG preview. Ưu tiên sửa lần lượt: silhouette → tỷ lệ/pose → khối sáng tối → palette → chi tiết. Mỗi vòng chỉ sửa một nhóm.
- Gợi ý checker là cờ để nhìn lại, không phải luật tuyệt đối: pixel đơn có thể là điểm sáng; chuyển tâm lớn có thể là chuyển động có chủ ý.
