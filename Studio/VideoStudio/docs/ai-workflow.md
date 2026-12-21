# AI CLI Workflow — Dựng video gọn nhẹ trên điện thoại & PC

## Quy trình mặc định (5 bước)
1. **Chốt brief ngắn**: format (`16_9_360p_fast` cho Termux/nhanh, `16_9_720p` cho PC ngang, `9_16_short` cho TikTok/Reels/Shorts `1080×1920 @ 30fps`), thời lượng, style, asset SpriteStudio đầu vào, có BGM/SFX/VO không.
2. **Viết `.video-work/project.video.json`** (dựa trên `presets/templates/showcase_tool.video.json`; dùng **tiếng Việt có dấu đầy đủ**).
3. **Review JSON trước khi render**:
   ```sh
   node "$VTOOL/video-ai.mjs" review .video-work/project.video.json --json
   ```
   Sửa hết lỗi `MISSING_ASSET`, `SHOT_EMPTY`, `TEXT_OVERFLOW`, `SAFE_AREA_CLIP`, `SPRITE_BLUR`, `LOW_CONTRAST`.
4. **Soi storyboard rồi build**:
   ```sh
   node "$VTOOL/video-ai.mjs" storyboard .video-work/project.video.json --out .video-work/board.png
   node "$VTOOL/video-ai.mjs" build .video-work/project.video.json --out ./dist-video --format auto
   ```
   Khi build có `captions[]` hoặc `vo`, tool tự sinh thêm `<name>_vo_script.json` và `<name>_vo_script.md` kèm mốc thời gian từng câu.
5. **Ghép lồng tiếng (VO) không cần render lại video**:
   ```sh
   node "$VTOOL/video-ai.mjs" mux-vo ./dist-video/project.mp4 voiceover.wav --out ./dist-video/project_vo.mp4 --lufs -14
   ```
   Dùng `ffmpeg -c:v copy` (rất nhanh trên cả điện thoại), tự hạ nhạc nền (`sidechaincompress`) khi có tiếng đọc và chuẩn hóa âm lượng `-14 LUFS`.

## An toàn thời lượng âm thanh
- `encoder.mjs` **không dùng `-shortest`**. Mọi track BGM/SFX được trộn qua `filter_complex` (`adelay`, `atrim`, `aloop`/`-stream_loop`, `afade`, `amix`), pad im lặng (`apad=whole_dur=...`) và khóa đúng thời lượng video bằng `-t`. BGM ngắn hơn video sẽ **không bao giờ cắt cụt đuôi video**.
