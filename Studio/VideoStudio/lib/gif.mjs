// lib/gif.mjs — Zero-dependency GIF89a animated writer (exact palette <= 255 colors, 6x6x6 + gray fallback).
// Keeps memory tight for mobile/Termux environments by writing directly per frame.

export function encodeGif(frames, width, height, delaysMs = [], loop = true) {
  if (!frames.length || width < 1 || height < 1) {
    throw new Error('GIF cần ít nhất một frame hợp lệ.');
  }
  const palette = [[0, 0, 0]];
  const colorMap = new Map();
  let exact = true;

  // Sample up to 32 spread frames for fast palette probing on long videos
  const step = Math.max(1, Math.floor(frames.length / 32));
  for (let fi = 0; fi < frames.length && exact; fi += step) {
    const px = frames[fi];
    for (let i = 0; i < px.length; i += 4) {
      if (px[i + 3] < 128) continue;
      const key = (px[i] << 16) | (px[i + 1] << 8) | px[i + 2];
      if (!colorMap.has(key)) {
        if (palette.length >= 256) { exact = false; break; }
        colorMap.set(key, palette.length);
        palette.push([px[i], px[i + 1], px[i + 2]]);
      }
    }
  }

  if (!exact) {
    colorMap.clear();
    palette.splice(0, palette.length, [0, 0, 0]);
    const levels = [0, 51, 102, 153, 204, 255];
    for (const r of levels) for (const g of levels) for (const b of levels) palette.push([r, g, b]);
    for (let i = 1; i < 40; i++) {
      const v = Math.round((i * 255) / 40);
      palette.push([v, v, v]);
    }
  }
  while (palette.length < 256) palette.push([0, 0, 0]);

  const mapColor = (r, g, b) => {
    const key = (r << 16) | (g << 8) | b;
    const hit = colorMap.get(key);
    if (hit !== undefined) return hit;
    if (exact) {
      // Nearest fallback if an unsampled frame introduced a rare color
      let bestIdx = 1, bestDist = Infinity;
      for (let i = 1; i < palette.length; i++) {
        const dr = r - palette[i][0], dg = g - palette[i][1], db = b - palette[i][2];
        const d = dr * dr + dg * dg + db * db;
        if (d < bestDist) { bestDist = d; bestIdx = i; }
      }
      colorMap.set(key, bestIdx);
      return bestIdx;
    }
    const ri = Math.round(r / 51), gi = Math.round(g / 51), bi = Math.round(b / 51);
    const idx = 1 + ri * 36 + gi * 6 + bi;
    colorMap.set(key, idx);
    return idx;
  };

  const chunks = [];
  const header = [71, 73, 70, 56, 57, 97, width & 255, (width >> 8) & 255, height & 255, (height >> 8) & 255, 247, 0, 0];
  for (const c of palette) header.push(c[0], c[1], c[2]);
  if (frames.length > 1 && loop) {
    header.push(33, 255, 11, 78, 69, 84, 83, 67, 65, 80, 69, 50, 46, 48, 3, 1, 0, 0, 0);
  }
  chunks.push(Buffer.from(header));

  const idx = new Uint8Array(width * height);
  for (let fi = 0; fi < frames.length; fi++) {
    const px = frames[fi];
    for (let p = 0; p < idx.length; p++) {
      const o = p * 4;
      idx[p] = px[o + 3] < 128 ? 0 : mapColor(px[o], px[o + 1], px[o + 2]);
    }
    const delay = Math.max(2, Math.round((delaysMs[fi] ?? 80) / 10));
    const head = [
      33, 249, 4, 9, delay & 255, (delay >> 8) & 255, 0, 0,
      44, 0, 0, 0, 0, width & 255, (width >> 8) & 255, height & 255, (height >> 8) & 255, 0, 8,
    ];
    chunks.push(Buffer.from(head));

    const codes = [];
    let bits = 0, acc = 0;
    const put = (code, size) => {
      acc |= code << bits;
      bits += size;
      while (bits >= 8) {
        codes.push(acc & 255);
        acc >>>= 8;
        bits -= 8;
      }
    };
    const dict = new Map();
    let codeSize = 9, nextCode = 258, prev = idx[0];
    put(256, codeSize);
    for (let i = 1; i < idx.length; i++) {
      const sym = idx[i];
      const key = (prev << 8) | sym;
      const got = dict.get(key);
      if (got !== undefined) prev = got;
      else {
        put(prev, codeSize);
        if (nextCode < 4096) {
          dict.set(key, nextCode++);
          if (nextCode > (1 << codeSize) && codeSize < 12) codeSize++;
        } else {
          put(256, codeSize);
          dict.clear();
          codeSize = 9;
          nextCode = 258;
        }
        prev = sym;
      }
    }
    put(prev, codeSize);
    put(257, codeSize);
    if (bits) codes.push(acc & 255);

    const body = [];
    for (let i = 0; i < codes.length; i += 255) {
      const n = Math.min(255, codes.length - i);
      body.push(n);
      for (let j = 0; j < n; j++) body.push(codes[i + j]);
    }
    body.push(0);
    chunks.push(Buffer.from(body));
  }
  chunks.push(Buffer.from([59]));
  return Buffer.concat(chunks);
}
