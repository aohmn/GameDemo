// lib/parity.mjs — Verify 20/20 parity checks across 17 shared export/check helpers between HTML and CLI.
import { __cliQuadInfo, __cliCheckBoxyMetrics } from './checks.mjs';
import {
  __cliAutoCols, __cliClipLoop, __cliClipFps, __cliFrameDur,
  __cliDedupeFrames, __cliMkGodotTres, __cliMkGodotTscn,
  __cliApplyAlphaScissor, __cliQuantizeBuffer, __cliMkGodotSocketsGd
} from './export.mjs';

export function runParityCheck(htmlSrc, bad) {
  const extract = (name) => {
    const marker = 'function ' + name + '(';
    const i = htmlSrc.indexOf(marker);
    if (i < 0) throw new Error('HTML thiếu hàm ' + name);
    let pd = 0, p = htmlSrc.indexOf('(', i);
    for (; p < htmlSrc.length; p++) {
      if (htmlSrc[p] === '(') pd++;
      else if (htmlSrc[p] === ')') { pd--; if (pd === 0) break; }
    }
    let d = 0, s = htmlSrc.indexOf('{', p + 1), j = s;
    for (; j < htmlSrc.length; j++) {
      const ch = htmlSrc[j];
      if (ch === '"' || ch === "'") {
        const q = ch; j++;
        while (j < htmlSrc.length && htmlSrc[j] !== q) { if (htmlSrc[j] === '\\') j++; j++; }
        continue;
      }
      if (ch === '{') d++;
      else if (ch === '}') { d--; if (d === 0) return htmlSrc.slice(i, j + 1); }
    }
    throw new Error('Không đóng ngoặc cho hàm ' + name);
  };
  const names = ['__normDir', '__baseAnim', '__clipFps', '__clipLoop', '__frameDur', '__autoCols', '__dedupeFrames', '__extrudeCell', '__fmtDur', '__pascal', '__quadInfo', '__checkBoxyMetrics', '__mkGodotTres', '__mkGodotTscn', '__applyAlphaScissor', '__quantizeBuffer', '__mkGodotSocketsGd'];
  const code = names.map(extract).join('\n') + '\nreturn {' + names.join(',') + '};';
  const H = new Function(code)();
  const checks = [];
  const eq = (label, a, b) => {
    const sa = JSON.stringify(a), sb = JSON.stringify(b);
    if (sa !== sb) { bad(`PARITY lệch [${label}]:\n  HTML: ${sa}\n  CLI : ${sb}`); checks.push(false); }
    else checks.push(true);
  };
  for (const [n, w, h] of [[1, 64, 64], [4, 128, 128], [12, 64, 64], [24, 64, 64], [64, 130, 162], [100, 256, 256]]) {
    eq(`__autoCols(${n},${w},${h})`, H.__autoCols(n, w, h), __cliAutoCols(n, w, h));
  }
  const sampleSrc = { clipFps: { idle: 2, walk: 8 }, clipLoop: { cast: false }, clipsMeta: { bite: { loop: false } } };
  eq('__clipLoop cast', H.__clipLoop(sampleSrc, 'cast', {}), __cliClipLoop(sampleSrc, 'cast', {}));
  eq('__clipLoop cast_south', H.__clipLoop(sampleSrc, 'cast_south', {}), __cliClipLoop(sampleSrc, 'cast_south', {}));
  eq('__clipLoop bite', H.__clipLoop(sampleSrc, 'bite', {}), __cliClipLoop(sampleSrc, 'bite', {}));
  eq('__clipLoop idle', H.__clipLoop(sampleSrc, 'idle', {}), __cliClipLoop(sampleSrc, 'idle', {}));
  eq('__clipFps walk_east', H.__clipFps(sampleSrc, 'walk_east', 8, {}), __cliClipFps(sampleSrc, 'walk_east', 8, {}));
  eq('__frameDur 2.5', H.__frameDur({ duration: 2.5 }), __cliFrameDur({ duration: 2.5 }));
  const r1 = new Uint8Array([1, 2, 3, 255]), r2 = new Uint8Array([9, 8, 7, 255]), r3 = new Uint8Array([1, 2, 3, 255]);
  eq('__dedupeFrames', H.__dedupeFrames([r1, r2, r3]).map, __cliDedupeFrames([r1, r2, r3]).map);
  const samplePack = {
    name: 'test_fish',
    sheet: { frameWidth: 64, frameHeight: 64, scale: 2 },
    world: { pixelsPerUnit: 32 },
    anchor: { x: 32, y: 48 },
    fps: 8,
    frames: [
      { index: 0, x: 0, y: 0, w: 64, h: 64, clip: 'swim', duration: 1 },
      { index: 1, x: 64, y: 0, w: 64, h: 64, clip: 'bite', duration: 2 },
      { index: 2, x: 0, y: 0, w: 64, h: 64, clip: 'swim', duration: 1 }
    ],
    clips: {
      swim: { frames: [0, 2], fps: 6, loop: true },
      bite: { frames: [1], fps: 10, loop: false }
    },
    animations: { walk_west: { frames: [0], fps: 6, loop: true, mirror: true } }
  };
  eq('__quadInfo(128,96,36,1)', H.__quadInfo(128, 96, 36, 1), __cliQuadInfo(128, 96, 36, 1));
  const sq = new Uint8Array(16 * 16 * 4);
  for (let i = 3; i < sq.length; i += 4) sq[i] = 255;
  eq('__checkBoxyMetrics', H.__checkBoxyMetrics(sq, 16, 16), __cliCheckBoxyMetrics(sq, 16, 16));
  eq('__mkGodotTres', H.__mkGodotTres(samplePack, 'test_fish_sheet.png', { resPath: 'res://module/fish/assets/test_fish_sheet.png' }), __cliMkGodotTres(samplePack, 'test_fish_sheet.png', { resPath: 'res://module/fish/assets/test_fish_sheet.png' }));
  eq('__mkGodotTscn', H.__mkGodotTscn(samplePack, 'res://module/fish/assets/test_fish.tres'), __cliMkGodotTscn(samplePack, 'res://module/fish/assets/test_fish.tres'));
  const alphaBuf = new Uint8Array([255, 0, 0, 60, 0, 255, 0, 128, 0, 0, 255, 255]);
  eq('__applyAlphaScissor', Array.from(H.__applyAlphaScissor(alphaBuf, 128)), Array.from(__cliApplyAlphaScissor(alphaBuf, 128)));
  const qBuf = new Uint8Array([20, 20, 20, 255, 22, 22, 22, 255, 240, 40, 40, 255, 242, 42, 42, 255, 40, 200, 90, 255, 42, 202, 92, 255]);
  const hq = H.__quantizeBuffer(qBuf, 2), cq = __cliQuantizeBuffer(qBuf, 2);
  eq('__quantizeBuffer', { before: hq.before, after: hq.after, data: Array.from(hq.buffer) }, { before: cq.before, after: cq.after, data: Array.from(cq.buffer) });
  const sockPack = { ...samplePack, designSpec: { sockets: { grip: [17, 50], hand_south: [91.5, 99.5] }, landmarks: { head: [32, 16] } } };
  eq('__mkGodotSocketsGd', H.__mkGodotSocketsGd(sockPack), __cliMkGodotSocketsGd(sockPack));
  console.log(`PARITY  Đã kiểm tra ${checks.length}/${checks.length} hàm chia sẻ giữa Sprite Studio HTML & CLI.`);
}
