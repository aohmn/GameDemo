// lib/motion.mjs — Kiểm chuyển động (animation lint). Không chấm đẹp/xấu: chỉ bắt lỗi giật, khựng, trượt chân,
// kèm cách sửa bằng số để AI CLI sửa đúng 1 chỗ rồi chạy lại. 0 dependency.
// frames: mảng RGBA (Uint8Array|Uint8ClampedArray, w*h*4) CÙNG kích thước, theo thứ tự phát của 1 clip/1 góc.

const NOT_GROUND = /(jump|fly|swim|fall|float|hover|dash|teleport|death|dead)/i;
const BIG_MOVE = /(attack|slash|cast|hit|strike|shoot|skill)/i;
export const isGroundClip = name => !NOT_GROUND.test(String(name || ''));

const median = a => { const s = [...a].sort((x, y) => x - y); const m = s.length >> 1; return s.length ? (s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2) : 0; };
const pct = v => `${Math.round(v * 100)}%`;

function frameStats(px, w, h) {
  let n = 0, minY = h, maxY = -1, sx = 0, sy = 0;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    if (px[(y * w + x) * 4 + 3] === 0) continue;
    n++; sx += x; sy += y;
    if (y < minY) minY = y;
    if (y > maxY) maxY = y;
  }
  return { n, minY, maxY, cx: n ? sx / n : 0, cy: n ? sy / n : 0 };
}

function diffRatio(a, b) {
  let changed = 0, union = 0;
  for (let i = 0; i < a.length; i += 4) {
    const aa = a[i + 3] > 0, bb = b[i + 3] > 0;
    if (!aa && !bb) continue;
    union++;
    if (aa !== bb || a[i] !== b[i] || a[i + 1] !== b[i + 1] || a[i + 2] !== b[i + 2]) changed++;
  }
  return union ? changed / union : 0;
}

/**
 * @returns {{issues: {code,clip,frames,msg,fix}[], stats?: object}}
 * opts: clip, anchorY (toạ độ canvas), loop (mặc định true), ground, footTol (mặc định 2), stats, skip (mảng mã lỗi bỏ qua)
 */
export function motionLint(frames, w, h, opts = {}) {
  const { clip = 'clip', anchorY = null, loop = true, footTol = 2 } = opts;
  const ground = opts.ground !== undefined ? opts.ground : isGroundClip(clip);
  const n = frames.length, issues = [];
  const add = (code, fr, msg, fix) => issues.push({ code, clip, frames: fr, msg, fix });
  if (n < 2) return { issues };

  const st = frames.map(f => frameStats(f, w, h));
  const d = [];
  for (let i = 1; i < n; i++) d.push(diffRatio(frames[i - 1], frames[i]));
  const seam = loop ? diffRatio(frames[n - 1], frames[0]) : null;
  const med = median(d);

  const frozen = [];
  d.forEach((v, i) => { if (v === 0) frozen.push(i + 1, i + 2); });
  if (frozen.length) {
    add('FRAME_FROZEN', [...new Set(frozen)], `frame liền kề giống hệt nhau → khựng`,
      'đổi pose frame sau ≥1px/≥3° hoặc bỏ frame trùng');
  }
  if (loop && n >= 3 && seam === 0) {
    add('LOOP_DUP', [n, 1], `frame ${n} trùng frame 1 → khựng khi lặp`, `bỏ frame ${n} (loop tự nối về frame 1)`);
  }
  const popLimit = BIG_MOVE.test(clip) ? 0.8 : 0.6;
  const pops = d.map((v, i) => [v, i]).filter(([v]) => v > popLimit);
  if (pops.length) {
    add('FRAME_POP', [...new Set(pops.flatMap(([, i]) => [i + 1, i + 2]))],
      `đổi ${pops.map(([v, i]) => `${i + 1}→${i + 2}:${pct(v)}`).join(' ')} pixel giữa 2 frame`,
      'thêm frame trung gian hoặc giảm biên độ; giữ đầu/thân đứng yên, chỉ đổi phần chuyển động');
  }
  if (loop && n >= 3 && seam > 0 && med > 0 && seam > Math.max(0.25, med * 2.4)) {
    add('LOOP_SEAM', [n, 1], `chỗ nối vòng ${n}→1 đổi ${pct(seam)} (trung bình ${pct(med)}) → giật khi lặp`,
      `chỉnh frame ${n} gần frame 1 hơn (pose cuối = bước ngay trước pose đầu)`);
  }
  if (ground && n >= 3) {
    const ys = st.map(s => s.maxY);
    const m = median(ys);
    const bad = ys.map((y, i) => [y, i]).filter(([y]) => Math.abs(y - m) > footTol);
    if (bad.length) {
      const [wy, wi] = bad.reduce((a, b) => (Math.abs(b[0] - m) > Math.abs(a[0] - m) ? b : a));
      const dy = m - wy;
      add('FOOT_DRIFT', bad.map(([, i]) => i + 1), `chân (hàng thấp nhất) lệch tới ${Math.abs(dy)}px so với y=${m}`,
        `frame ${wi + 1}: dịch cả thân/chân ${dy > 0 ? '+' : ''}${dy}px theo y (torso translate y ${dy > 0 ? '+' : ''}${dy}) để chân chạm đất đều`);
    }
    if (anchorY !== null) {
      const diff = m - anchorY;
      if (Math.abs(diff) > 3) {
        add('FOOT_OFF_ANCHOR', [], `chân ở y=${m} nhưng anchor.y=${anchorY}`,
          `dịch nhân vật ${-diff > 0 ? '+' : ''}${-diff}px theo y hoặc đặt anchor.y=${m}`);
      }
    }
    const lim = Math.max(3, 0.12 * Math.min(w, h));
    const jumps = [];
    for (let i = 1; i < n; i++) {
      const j = Math.hypot(st[i].cx - st[i - 1].cx, st[i].cy - st[i - 1].cy);
      if (j > lim) jumps.push([i, j]);
    }
    if (jumps.length) {
      add('BODY_JUMP', [...new Set(jumps.flatMap(([i]) => [i, i + 1]))],
        `tâm khối nhảy ${jumps.map(([i, j]) => `${i}→${i + 1}:${j.toFixed(1)}px`).join(' ')}`,
        'giữ thân/đầu cố định giữa các frame, chỉ đổi tay/chân (đổi nhỏ ≤2px mỗi frame)');
    }
  }
  const skip = opts.skip || [];
  const out = { issues: issues.filter(i => !skip.includes(i.code)) };
  if (opts.stats) out.stats = { n, foot: st.map(s => s.maxY), diff: d.map(v => +v.toFixed(2)), seam: seam === null ? null : +seam.toFixed(2) };
  return out;
}

export const fmtMotion = i => `[${i.code}] ${i.clip}${i.frames && i.frames.length ? ' f' + i.frames.join(',') : ''}: ${i.msg} → ${i.fix}`;
