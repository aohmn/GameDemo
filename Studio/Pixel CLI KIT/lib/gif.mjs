/**
 * Pixel2D v2 — Pure JS LZW Animated GIF89a Encoder (zero dependencies).
 * Supports crisp nearest-neighbor pixel frames with transparency & looping.
 */

function lzwEncode(indices, minCodeSize) {
  const clearCode = 1 << minCodeSize;
  const eoiCode = clearCode + 1;
  let codeSize = minCodeSize + 1;
  let nextCode = eoiCode + 1;
  let dict = new Map();

  const bytes = [];
  let bitBuf = 0;
  let bitLen = 0;

  const writeCode = (code) => {
    bitBuf |= code << bitLen;
    bitLen += codeSize;
    while (bitLen >= 8) {
      bytes.push(bitBuf & 0xff);
      bitBuf >>>= 8;
      bitLen -= 8;
    }
  };

  const reset = () => {
    dict = new Map();
    codeSize = minCodeSize + 1;
    nextCode = eoiCode + 1;
  };

  writeCode(clearCode);
  let prefix = String(indices[0]);
  for (let i = 1; i < indices.length; i++) {
    const k = String(indices[i]);
    const combined = prefix + ',' + k;
    if (dict.has(combined)) {
      prefix = combined;
    } else {
      writeCode(prefix.includes(',') ? dict.get(prefix) : Number(prefix));
      if (nextCode < 4096) {
        dict.set(combined, nextCode++);
        if (nextCode === 1 << codeSize && codeSize < 12) codeSize++;
      } else {
        writeCode(clearCode);
        reset();
      }
      prefix = k;
    }
  }
  writeCode(prefix.includes(',') ? dict.get(prefix) : Number(prefix));
  writeCode(eoiCode);
  if (bitLen > 0) bytes.push(bitBuf & 0xff);

  // Split into <=255-byte sub-blocks
  const blocks = [];
  for (let i = 0; i < bytes.length; i += 255) {
    const slice = bytes.slice(i, i + 255);
    blocks.push(slice.length, ...slice);
  }
  blocks.push(0); // block terminator
  return Buffer.from(blocks);
}

/**
 * Encode an array of PixelGrid frames into an animated GIF89a Buffer.
 * @param {Array<{w:number,h:number,toRGBA:()=>Uint8ClampedArray}>} frames
 * @param {object} [opts]
 * @param {number} [opts.fps=6]
 */
export function encodeGIF(frames, opts = {}) {
  if (!frames.length) throw new Error('No frames provided to encodeGIF.');
  const w = frames[0].w;
  const h = frames[0].h;
  const delayCs = Math.max(2, Math.round(100 / Math.max(1, opts.fps || 6)));

  // Build global palette (index 0 = transparent)
  const colorToIdx = new Map();
  const palette = [[0, 0, 0]];
  const rgbaFrames = frames.map((f) => f.toRGBA());

  for (const rgba of rgbaFrames) {
    for (let i = 0; i < rgba.length; i += 4) {
      if (rgba[i + 3] < 128) continue;
      const key = (rgba[i] << 16) | (rgba[i + 1] << 8) | rgba[i + 2];
      if (!colorToIdx.has(key) && palette.length < 256) {
        colorToIdx.set(key, palette.length);
        palette.push([rgba[i], rgba[i + 1], rgba[i + 2]]);
      }
    }
  }

  let tableBits = 1;
  while ((1 << tableBits) < palette.length && tableBits < 8) tableBits++;
  const tableSize = 1 << tableBits;
  const minCodeSize = Math.max(2, tableBits);

  const parts = [];
  // Header + Logical Screen Descriptor
  parts.push(Buffer.from('GIF89a', 'ascii'));
  const lsd = Buffer.alloc(7);
  lsd.writeUInt16LE(w, 0);
  lsd.writeUInt16LE(h, 2);
  lsd[4] = 0x80 | ((tableBits - 1) << 4) | (tableBits - 1);
  lsd[5] = 0; // bg index
  lsd[6] = 0;
  parts.push(lsd);

  // Global Color Table
  const gct = Buffer.alloc(tableSize * 3);
  for (let i = 0; i < palette.length; i++) {
    gct[i * 3] = palette[i][0];
    gct[i * 3 + 1] = palette[i][1];
    gct[i * 3 + 2] = palette[i][2];
  }
  parts.push(gct);

  // NETSCAPE2.0 infinite loop block
  parts.push(
    Buffer.from([
      0x21, 0xff, 0x0b,
      0x4e, 0x45, 0x54, 0x53, 0x43, 0x41, 0x50, 0x45, 0x32, 0x2e, 0x30,
      0x03, 0x01, 0x00, 0x00, 0x00,
    ])
  );

  for (const rgba of rgbaFrames) {
    // Graphic Control Extension (dispose=2 restore bg, transparent=0)
    const gce = Buffer.alloc(8);
    gce[0] = 0x21;
    gce[1] = 0xf9;
    gce[2] = 0x04;
    gce[3] = 0x09; // disposal 2 + transparent flag
    gce.writeUInt16LE(delayCs, 4);
    gce[6] = 0; // transparent color index
    gce[7] = 0;
    parts.push(gce);

    // Image Descriptor
    const desc = Buffer.alloc(10);
    desc[0] = 0x2c;
    desc.writeUInt16LE(0, 1);
    desc.writeUInt16LE(0, 3);
    desc.writeUInt16LE(w, 5);
    desc.writeUInt16LE(h, 7);
    desc[9] = 0;
    parts.push(desc);

    const indices = new Uint8Array(w * h);
    for (let i = 0; i < w * h; i++) {
      const o = i * 4;
      if (rgba[o + 3] < 128) {
        indices[i] = 0;
      } else {
        const key = (rgba[o] << 16) | (rgba[o + 1] << 8) | rgba[o + 2];
        indices[i] = colorToIdx.get(key) ?? 0;
      }
    }
    parts.push(Buffer.from([minCodeSize]));
    parts.push(lzwEncode(indices, minCodeSize));
  }

  parts.push(Buffer.from([0x3b])); // trailer
  return Buffer.concat(parts);
}
