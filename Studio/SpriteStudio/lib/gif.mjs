// Lightweight GIF89a writer for generated animation previews (no external dependencies).
export function encodeGif(frames, width, height, delaysMs = []) {
  if (!frames.length || width < 1 || height < 1) throw new Error('GIF cần ít nhất một frame hợp lệ.');
  const palette = [[0, 0, 0]];
  const colorMap = new Map();
  let exact = true;
  for (const pixels of frames) for (let i = 0; i < pixels.length; i += 4) {
    if (pixels[i + 3] < 128) continue;
    const key = (pixels[i] << 16) | (pixels[i + 1] << 8) | pixels[i + 2];
    if (!colorMap.has(key)) {
      if (palette.length >= 256) { exact = false; break; }
      colorMap.set(key, palette.length);
      palette.push([pixels[i], pixels[i + 1], pixels[i + 2]]);
    }
  }
  if (!exact) {
    colorMap.clear(); palette.splice(0, palette.length, [0, 0, 0]);
    const levels = [0, 51, 102, 153, 204, 255];
    for (const r of levels) for (const g of levels) for (const b of levels) palette.push([r, g, b]);
    for (let i = 1; i < 40; i++) { const v = Math.round(i * 255 / 40); palette.push([v, v, v]); }
  }
  while (palette.length < 256) palette.push([0, 0, 0]);
  const mapColor = (r, g, b) => {
    const key = (r << 16) | (g << 8) | b;
    if (colorMap.has(key)) return colorMap.get(key);
    const ri = Math.round(r / 51), gi = Math.round(g / 51), bi = Math.round(b / 51);
    const idx = 1 + ri * 36 + gi * 6 + bi;
    colorMap.set(key, idx); return idx;
  };
  const out = [71,73,70,56,57,97, width & 255, width >> 8 & 255, height & 255, height >> 8 & 255, 247,0,0];
  for (const c of palette) out.push(c[0], c[1], c[2]);
  if (frames.length > 1) out.push(33,255,11,78,69,84,83,67,65,80,69,50,46,48,3,1,0,0,0);
  for (let fi = 0; fi < frames.length; fi++) {
    const px = frames[fi], idx = new Uint8Array(width * height);
    for (let p = 0; p < idx.length; p++) idx[p] = px[p * 4 + 3] < 128 ? 0 : mapColor(px[p * 4], px[p * 4 + 1], px[p * 4 + 2]);
    const delay = Math.max(2, Math.round((delaysMs[fi] || 100) / 10));
    out.push(33,249,4,9, delay & 255, delay >> 8 & 255,0,0, 44,0,0,0,0, width & 255,width >> 8 & 255,height & 255,height >> 8 & 255,0,8);
    const codes = []; let bits = 0, acc = 0;
    const put = (code, size) => { acc |= code << bits; bits += size; while (bits >= 8) { codes.push(acc & 255); acc >>>= 8; bits -= 8; } };
    const dict = new Map(); let codeSize = 9, nextCode = 258, prev = idx[0];
    put(256, codeSize);
    for (let i = 1; i < idx.length; i++) {
      const sym = idx[i], key = (prev << 8) | sym;
      if (dict.has(key)) prev = dict.get(key);
      else {
        put(prev, codeSize);
        if (nextCode < 4096) {
          dict.set(key, nextCode++);
          if (nextCode > (1 << codeSize) && codeSize < 12) codeSize++;
        } else { put(256, codeSize); dict.clear(); codeSize = 9; nextCode = 258; }
        prev = sym;
      }
    }
    put(prev, codeSize); put(257, codeSize); if (bits) codes.push(acc & 255);
    for (let i = 0; i < codes.length; i += 255) { const n = Math.min(255, codes.length - i); out.push(n, ...codes.slice(i, i + n)); }
    out.push(0);
  }
  out.push(59);
  return Buffer.from(out);
}
