# AGENTS.md — Game câu cá mobile phong cách HD-2D
## SKILL.md
## Mục tiêu dự án

Xây dựng một game câu cá mobile thư giãn, dễ chơi bằng cảm ứng và giàu cảm giác khám phá. Phong cách **HD-2D** kết hợp **map môi trường dựng bằng 3D** với **nhân vật người chơi, NPC, cá, động vật và vật thể gameplay thể hiện bằng sprite 2D pixel art độ phân giải cao**; HUD và menu cũng là giao diện 2D. Công trình, địa hình, mặt nước và đạo cụ môi trường được dựng bằng mesh/shader 3D. Thế giới cần có nhiều chi tiết để ngắm nhìn, nhưng người chơi vẫn phải nhận ra đường đi, bờ câu và điểm tương tác ngay lập tức trên màn hình điện thoại.

Dự án hiện dùng Godot 4.8, renderer GL Compatibility và Jolt Physics. Hãy giữ khả năng mở dự án bằng cấu hình hiện tại; chỉ thay renderer hoặc thiết lập nền tảng khi nhiệm vụ yêu cầu và thay đổi đó đã được kiểm tra trong dự án.

## Trải nghiệm cốt lõi

Ưu tiên ba điều sau:

1. **Câu cá có nhịp rõ ràng:** chọn điểm câu và mồi, quăng cần, nhận biết cá cắn, kéo cá vào bờ, rồi xem thông tin con cá vừa bắt.
2. **Khám phá có phần thưởng:** mỗi khu vực có hình dáng, âm thanh, cá và vật phẩm riêng; lối mở khu mới phải dễ hiểu.
3. **Thư giãn, không gây ức chế:** thao tác dễ học, phản hồi rõ, thất bại không làm mất quá nhiều tiến trình.

Vòng chơi chính: đi quanh bản đồ → tìm điểm câu → chọn cần/mồi → câu cá → thêm cá vào sổ sưu tập và nhận thưởng → nâng cấp dụng cụ hoặc mở khu vực mới.

## Định hướng hình ảnh

- Dùng góc nhìn 3D xiên/isometric với camera ổn định; ưu tiên camera orthographic để hình khối và vị trí trên bản đồ dễ đọc. Phối hợp phối cảnh, ánh sáng và bóng đổ của map 3D với nhân vật 2D theo ngôn ngữ HD-2D.
- Dựng map runtime bằng mesh và shader; không dùng texture/hình asset làm mặt phẳng thay thế địa hình, mặt nước, công trình hoặc đạo cụ môi trường. Player, NPC nhân vật, cá, động vật và vật thể gameplay dùng sprite/texture asset pixel art 2D, đặt trong world bằng billboard hoặc lớp giao diện sao cho luôn rõ hướng và không bị che bất ngờ. Hiệu ứng môi trường của map dựng bằng mesh hoặc shader.
- Giữ một lưới pixel, tỉ lệ nhân vật và hướng sáng nhất quán. Texture pixel art phải dùng lọc nearest, không làm nhòe hoặc nội suy mềm. Tránh dịch sprite theo tọa độ lẻ gây rung hình; nếu camera hoặc vật thể chuyển động, giữ chuyển động ổn định theo lưới đã chọn.
- “HD pixel art” nghĩa là pixel art có cụm màu và đường nét được chăm chút, không phải ảnh mờ hoặc phóng to bằng lọc làm nhòe. Kết hợp sprite sắc nét với map 3D có chiều sâu; dùng bảng màu ấm, dịu và dành độ sáng/tương phản cao cho phao, cá đang cắn, điểm tương tác và vật phẩm quan trọng.
- Mọi asset pixel art 2D (player, NPC, động vật, cá, icon UI, vật phẩm, hiệu ứng sprite) đều phải được vẽ bằng công cụ **Sprite Studio** (`Sprite Studio/Sprite-Studio-3_0.html`, kiểm tra/xuất bằng `Sprite Studio/sprite-check.mjs`); không tự vẽ bằng script cắt ảnh, không dùng PNG/asset ngoài chưa qua Sprite Studio. Quy trình: đọc `Sprite Studio/AGENTS.md`, viết JSON sprite-agent, chạy `sprite-check.mjs` tới khi OK rồi xuất PNG/metadata/`.tres` vào `assets/` của module sở hữu. Dùng lọc nearest khi hiển thị sprite trong game.
- Có thể thêm gợn nước, phản chiếu cách điệu, lá lay, sương nhẹ, đom đóm, bóng đổ và hạt bụi. Hiệu ứng phải hỗ trợ không khí, không che phao, cá hay lối đi.
- Trang trí bản đồ nhiều lớp: tiền cảnh, khu vực người chơi đi lại, mặt nước và hậu cảnh. Không đặt chi tiết trang trí lên trên điểm câu, lối đi, nhân vật hoặc vật tương tác.

## Bản sắc Việt Nam

- Map mở đầu lấy cảm hứng từ làng quê Bắc Bộ ven sông: cổng làng gạch, lũy tre, sân đình, giếng làng, mái ngói đỏ, cây gạo nở hoa đỏ cạnh bến đò, ruộng lúa và ao sen.
- Giữ đúng một vùng văn hóa trong cùng map; không trộn mái nhà, cây cối, thuyền bè và trang phục đặc trưng của nhiều vùng nếu không có lý do trong cốt truyện.
- Biển hiệu, tên địa điểm, lời nhắc và vật phẩm dùng tiếng Việt tự nhiên. Dùng vật liệu và hình dáng quen thuộc của làng quê, tránh biến bối cảnh thành sân khấu trang trí chỉ có nón lá và đèn lồng.
- Các map sau có thể lấy cảm hứng vùng miền khác, nhưng cần chọn chủ đề nhất quán trước khi tạo asset.

## Thiết kế bản đồ

Tạo cảm giác một nơi câu cá nhỏ nhưng sống động. Bản đồ nên có một bến hoặc trại trung tâm làm điểm nghỉ và hướng dẫn, sau đó mở dần các vùng có đặc trưng riêng như hồ sen, khúc suối, vịnh đá và chân thác. Mỗi vùng nên có:

- Một landmark dễ nhớ nhìn thấy từ xa.
- Bờ nước và điểm đứng câu rõ ràng, có đủ khoảng trống để nhân vật và cần câu hiện ra.
- Chi tiết môi trường theo chủ đề: lau sậy, bèo, cầu gỗ, thuyền, lưới, chum, đá phủ rêu, hoa dại, đèn lồng hoặc biển chỉ đường.
- Ít nhất một lý do để quay lại, chẳng hạn loài cá theo thời tiết/giờ trong ngày, nhiệm vụ, vật phẩm sưu tập hoặc điểm câu bí mật.
- Ranh giới va chạm rõ; không để đồ trang trí tạo cảm giác đi được nhưng thực tế bị chặn.

Chi tiết nền không được cạnh tranh với mục tiêu chơi. Dùng hình dáng, màu sắc hoặc biểu tượng nhất quán để người chơi nhận ra nơi có thể đứng, nơi có thể tương tác và vùng nước có thể câu.

## Cơ chế câu cá

- Tách thao tác câu thành các bước dễ đọc: chọn vị trí, quăng cần, chờ phao, cá cắn, kéo cá và kết quả.
- Cho thấy phản hồi bằng hoạt ảnh phao, vòng nước, âm thanh và chỉ dẫn ngắn; không chỉ dựa vào chữ hoặc màu sắc.
- Mỗi loài cá tổ chức trong một thư mục riêng tại `module/fish/species/<id>/` (gồm `species.gd` và `assets/`). Mỗi loài có nhiều biến thể với độ quý hiếm, tính cách (`temperament`), trí tuệ (`intelligence`), sức kéo, môi trường sống và ít nhất một biến thể Boss (`is_boss: true`). Cá bơi trong map dùng sprite 2D; mỗi loài cần tên, hình minh họa, kích thước/độ hiếm và mô tả trong sổ cá.
- Mồi, cần câu và nâng cấp nên tạo khác biệt dễ hiểu. Tránh chỉ tăng chỉ số mà không có phản hồi hình ảnh hoặc tác động lên cách chơi.
- Tách dữ liệu cá, mồi, dụng cụ và điểm câu khỏi logic điều khiển để thêm nội dung mà không phải sửa nhiều hệ thống.
- Bản bắt đầu cần đủ dễ để người chơi hiểu cách chơi trong lần câu đầu; chỉ tăng độ khó sau khi đã dạy rõ thao tác.

## Điều khiển và giao diện

- Chỉ hỗ trợ gameplay bằng cảm ứng trên mobile: joystick ảo, chạm mặt đất để đi tới điểm và các nút UI. Không thêm điều khiển gameplay bằng chuột, bàn phím, tay cầm, action Input Map cho các thiết bị đó hoặc polling các thiết bị đó.
- Joystick ảo bên trái là cách di chuyển chính; nút hành động bên phải đưa người chơi tới bến và thực hiện thao tác câu. Chạm mặt đất có thể dùng làm cách đi tới điểm thay thế.
- Không bắt người chơi dùng đồng thời nhiều ngón cho thao tác chính. Nút câu cá cần dễ chạm, có trạng thái nhấn/thả rõ và không đòi hỏi phản xạ chạm chính xác đến từng pixel.
- Giữ `input_devices/pointing/emulate_mouse_from_touch=true` để các `Control` button nhận thao tác chạm theo cơ chế Godot; đây chỉ là cầu nối touch cho UI. Giữ `emulate_touch_from_mouse=false` và không xử lý sự kiện chuột như input gameplay.
- Các hành động tối thiểu: di chuyển, tương tác, quăng/kéo cần, mở túi đồ và mở sổ cá. Có thể dùng rung nhẹ cho cá cắn hoặc bắt được cá, nhưng phải tôn trọng thiết lập rung của thiết bị và có cách tắt.
- Thiết kế vùng chạm đủ lớn theo mật độ điểm ảnh của thiết bị; đặt nút trong tầm với của ngón cái. HUD không che nhân vật, phao hoặc phần mặt nước đang câu.
- Game khóa ở hướng ngang; dùng cảm biến để xoay giữa hướng ngang chuẩn và hướng ngang đảo ngược. Giao diện co giãn theo tỷ lệ màn hình ngang và vùng an toàn quanh tai thỏ, camera đục lỗ, bo góc và thanh hệ thống.
- Khi có nhiều lựa chọn, hiển thị tên và tác dụng ngắn của cần, mồi, cá và điểm câu. Dùng biểu tượng cùng chữ hoặc hình dạng, không dùng màu làm dấu hiệu duy nhất.
- Thông báo bắt cá cần cho thấy hình cá, tên, độ hiếm và tùy chọn đóng/quay lại chơi mà không buộc người chơi qua nhiều màn hình.

## Yêu cầu riêng cho mobile

- Ưu tiên thao tác một tay cho các hành động thường xuyên; menu hoặc thao tác phụ có thể cần hai tay nhưng không được chặn vòng chơi cơ bản.
- Khi ứng dụng bị chuyển nền, nhận cuộc gọi hoặc khóa màn hình, tạm dừng thời gian câu cá và không làm mất kết quả đã nhận. Tự lưu sau khi bắt cá, đổi trang bị, hoàn thành nhiệm vụ và mở khu vực.
- Giữ thời gian vào game ngắn, chữ đọc được trên màn hình nhỏ và các thao tác quan trọng hoạt động ngoại tuyến. Không yêu cầu đăng nhập hoặc kết nối mạng cho vòng chơi cốt lõi.
- Thiết kế không phụ thuộc vào một tỉ lệ màn hình ngang cụ thể. Kiểm tra cả màn hình ngang hẹp và rộng; giữ camera, HUD và vùng chạm bên trong vùng an toàn.

## Cấu trúc kỹ thuật

- Chia scene theo chức năng và khả năng tái sử dụng: thế giới/khu vực, người chơi, điểm tương tác, hệ thống câu cá, HUD, túi đồ và sổ cá.
- Bắt buộc mỗi file giữ dưới 150 dòng; nếu vượt quá phải tách nhỏ thành các module hoặc file con rõ ràng.
- Giữ logic di chuyển, câu cá, quản lý tiến trình và giao diện tách biệt. Dùng signal hoặc giao diện rõ ràng giữa các hệ thống thay vì để các scene tìm và sửa sâu trạng thái của nhau.
- Ưu tiên tài nguyên dữ liệu của Godot cho danh sách cá, mồi, dụng cụ, nhiệm vụ và điểm câu. Tránh mã hóa cùng một thông tin ở nhiều nơi.
- Tổ chức thư mục nhất quán khi tạo nội dung mới. Gợi ý: `scenes/`, `scripts/`, `assets/2d/`, `assets/3d/`, `assets/audio/`, `data/`.
- Đặt tên scene, script, node và resource theo chức năng; tránh tên chung chung như `Node2`, `NewScene` hoặc `test_final` trong nội dung được giữ lại.
- Lưu tiến trình tối thiểu gồm khu vực đã mở, cá đã bắt, vật phẩm và nâng cấp. Khi thay định dạng lưu, xử lý được trường hợp save cũ thiếu dữ liệu.
- Không thêm asset có giấy phép không rõ. Asset tạm cần được đánh dấu và không được xem là hoàn thiện.

## Hiệu năng và khả năng đọc

- Ưu tiên hiệu năng trên điện thoại tầm trung: giữ tốc độ khung hình ổn định, nhắm tối thiểu 30 FPS trên thiết bị nền và hỗ trợ 60 FPS khi thiết bị đáp ứng. Tránh tải CPU/GPU liên tục gây nóng hoặc hao pin khi người chơi đang chờ cá cắn.
- Giới hạn vật thể động, hạt, đổ bóng thời gian thực và hiệu ứng trong tầm nhìn; tái sử dụng scene, atlas cho sprite 2D và dùng mesh gộp/MultiMesh cho chi tiết map lặp lại khi phù hợp.
- Không tạo node hoặc vật lý riêng cho mọi hạt cỏ nhỏ. Chi tiết nền tĩnh của map dùng mesh gộp hoặc shader đơn giản, không dùng texture asset.
- Kiểm tra camera và UI trên nhiều độ phân giải, mật độ điểm ảnh và tỉ lệ màn hình. Giữ HUD trong vùng an toàn, không để camera cắt mất phao hoặc vật thể cần tương tác.
- Cảnh 3D phải giữ tương phản đủ để sprite pixel art nổi bật; tránh ánh sáng, bloom hoặc hậu kỳ làm mềm cạnh pixel.

## Đồng bộ thay đổi và tài liệu

- Khi nhận yêu cầu sửa tính năng, luôn rà soát và cập nhật trong cùng nhiệm vụ mọi file liên quan: script, scene, cấu hình project/Input, resource, hướng dẫn chạy, tài liệu kiến trúc và roadmap khi trạng thái triển khai thay đổi.
- Tìm các tham chiếu và tài liệu mô tả hành vi cũ trước khi kết thúc; sửa hoặc xóa nội dung đã lỗi thời để các file trong dự án cùng phản ánh một thiết kế.
- Chỉ cập nhật tài liệu có liên quan tới thay đổi; không sửa tài liệu không liên quan chỉ để tạo diff.
- Nếu thay đổi quy tắc mặc định hoặc kiến trúc dự án, cập nhật chính `AGENTS.md` để các lần làm việc sau áp dụng thống nhất.

## Tiêu chí hoàn thành tính năng

Một thay đổi được xem là hoàn chỉnh khi:

- Chạy được trong cấu hình Godot hiện có, không tạo lỗi mở scene hoặc tài nguyên và có thể thao tác bằng cảm ứng.
- Người chơi hiểu tính năng qua hình ảnh, điều khiển và phản hồi trong game.
- Nội dung mới khớp phong cách HD-2D (map 3D kết hợp nhân vật/động vật 2D), không làm mất khả năng đọc đường đi hoặc điểm câu.
- Dữ liệu mới có thể mở rộng hợp lý và được lưu nếu ảnh hưởng tiến trình.
- Giao diện vẫn dùng được trên điện thoại nhiều kích thước, tôn trọng vùng an toàn và không chặn thao tác câu cá.
