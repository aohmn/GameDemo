#!/usr/bin/env node
/**
 * rig3d.mjs — Pure Node.js 3D Skeleton -> 2.5D Pixel Art Rasterizer (0 npm dependencies).
 * Commands:
 *   node rig3d.mjs render <spec.rig3d.json> --out <dir> [--pitch 18] [--size 64] [--clip all|walk,idle] [--clip-angles S,SE,...] [--fps 10] [--no-gif] [--no-shared-clips] [--masks] [--godot] [--json]
 *   node rig3d.mjs clips [spec.rig3d.json] [--no-shared-clips] [--json]
 *   node rig3d.mjs selftest
 */
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { encodePNG } from './lib/png.mjs';
import { encodeGif } from './lib/gif.mjs';
import { renderRig3DFrame, sampleClipPose, validateRig3DSpec } from './lib/raster3d.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const MAX_ATLAS_DIM = 4096;
const GIF_ANGLES = new Set(['S', 'E']);

// Screen-space compass mapping (yaw rotates world by -yaw around +Y; +Z faces viewer at S):
// S=0 (down), SE=315 (down-right), E=270 (right), NE=225 (up-right),
// N=180 (up), NW=135 (up-left), W=90 (left), SW=45 (down-left).
const ANGLES_8 = [
  ['S', 0], ['SE', 315], ['E', 270], ['NE', 225],
  ['N', 180], ['NW', 135], ['W', 90], ['SW', 45],
];

const SHARED_CLIPS_PATH = path.join(HERE, 'lib', 'shared_clips.json');
function loadSharedClips() {
  if (!fs.existsSync(SHARED_CLIPS_PATH)) return {};
  return JSON.parse(fs.readFileSync(SHARED_CLIPS_PATH, 'utf8'));
}

function getClipBones(clip) {
  const set = new Set();
  for (const k of clip?.keys || []) {
    for (const bid of Object.keys(k?.pose || {})) set.add(bid);
  }
  return [...set];
}

function resolveClips(spec, useShared = true) {
  const shared = (useShared && spec?.useSharedClips !== false) ? loadSharedClips() : {};
  const own = (spec?.clips && typeof spec.clips === 'object') ? spec.clips : {};
  const boneIds = Array.isArray(spec?.bones) ? new Set(spec.bones.map(b => b.id)) : null;
  const merged = {};
  const sources = {};
  const missingByClip = {};
  for (const [k, v] of Object.entries(shared)) {
    merged[k] = v;
    sources[k] = 'shared';
    if (!own[k] && boneIds) {
      const miss = getClipBones(v).filter(b => !boneIds.has(b));
      if (miss.length) missingByClip[k] = miss;
    }
  }
  for (const [k, v] of Object.entries(own)) {
    merged[k] = v;
    sources[k] = shared[k] ? 'preset (override)' : 'preset';
  }
  return { merged, sources, missingByClip };
}

function parseArgs(argv) {
  const out = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a.startsWith('--')) {
      const k = a.slice(2);
      const next = argv[i + 1];
      if (!next || next.startsWith('--')) out[k] = true;
      else { out[k] = next; i++; }
    } else out._.push(a);
  }
  return out;
}

function fail(args, message, errors = [message]) {
  if (args.json) console.log(JSON.stringify({ ok: false, error: message, errors }));
  else console.error(`Rig3D ERROR: ${message}`);
  process.exit(1);
}

function blit(dst, dw, dh, src, sw, sh, ox, oy) {
  for (let y = 0; y < sh; y++) {
    const dy = oy + y;
    if (dy < 0 || dy >= dh) continue;
    for (let x = 0; x < sw; x++) {
      const dx = ox + x;
      if (dx < 0 || dx >= dw) continue;
      const si = (y * sw + x) * 4;
      const a = src[si + 3];
      if (!a) continue;
      const di = (dy * dw + dx) * 4;
      dst[di] = src[si];
      dst[di + 1] = src[si + 1];
      dst[di + 2] = src[si + 2];
      dst[di + 3] = 255;
    }
  }
}

function fillChecker(buf, w, h, cell = 8, c1 = [32, 39, 54], c2 = [42, 50, 68]) {
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const c = (((x / cell) | 0) + ((y / cell) | 0)) % 2 === 0 ? c1 : c2;
      const o = (y * w + x) * 4;
      buf[o] = c[0]; buf[o + 1] = c[1]; buf[o + 2] = c[2]; buf[o + 3] = 255;
    }
  }
}

function writeGodot4Pack(outDir, name, size, anchor, atlasW, atlasH, clipsMeta, files) {
  const tresLines = [
    `[gd_resource type="SpriteFrames" load_steps=${clipsMeta.reduce((s, c) => s + c.frames.length, 0) + 1} format=3]`,
    '',
    `[ext_resource type="Texture2D" path="./atlas.png" id="1_tex"]`,
    '',
  ];
  let idx = 1;
  const subIds = {};
  for (const c of clipsMeta) {
    subIds[c.name] = [];
    for (const f of c.frames) {
      const sid = `AtlasTexture_${idx++}`;
      subIds[c.name].push(sid);
      tresLines.push(`[sub_resource type="AtlasTexture" id="${sid}"]`);
      tresLines.push(`atlas = ExtResource("1_tex")`);
      tresLines.push(`region = Rect2(${f.x}, ${f.y}, ${size}, ${size})`);
      tresLines.push('');
    }
  }
  tresLines.push('[resource]');
  tresLines.push('animations = [');
  for (let ci = 0; ci < clipsMeta.length; ci++) {
    const c = clipsMeta[ci];
    tresLines.push('{');
    tresLines.push(`"frames": [${subIds[c.name].map(s => `{"duration": 1.0, "texture": SubResource("${s}")}`).join(', ')}],`);
    tresLines.push(`"loop": ${c.loop ? 'true' : 'false'}, "name": &"${c.name}", "speed": ${c.fps.toFixed(1)}`);
    tresLines.push(ci < clipsMeta.length - 1 ? '},' : '}');
  }
  tresLines.push(']');

  const tresPath = path.join(outDir, `${name}.tres`);
  fs.writeFileSync(tresPath, tresLines.join('\n') + '\n');
  files.push(`${name}.tres`);

  const defaultAnim = (clipsMeta.find(c => c.name === 'idle_S') || clipsMeta.find(c => c.name.endsWith('_S')) || clipsMeta[0])?.name || 'idle_S';
  const tscn = [
    '[gd_scene load_steps=2 format=3]',
    '',
    `[ext_resource type="SpriteFrames" path="./${name}.tres" id="1_sf"]`,
    '',
    `[node name="${name}" type="Node3D"]`,
    '',
    '[node name="Sprite" type="AnimatedSprite3D" parent="."]',
    'billboard = 2',
    'texture_filter = 0',
    `pixel_size = 0.02`,
    `offset = Vector2(0, ${(size / 2 - (size - anchor[1])).toFixed(1)})`,
    'sprite_frames = ExtResource("1_sf")',
    `animation = &"${defaultAnim}"`,
    `autoplay = "${defaultAnim}"`,
    '',
  ].join('\n');
  const tscnPath = path.join(outDir, `${name}.tscn`);
  fs.writeFileSync(tscnPath, tscn);
  files.push(`${name}.tscn`);

  const assetJson = {
    format: 'studio-rig3d-asset',
    name,
    sheet: { path: 'atlas.png', width: atlasW, height: atlasH, frameWidth: size, frameHeight: size },
    anchor,
    clips: Object.fromEntries(clipsMeta.map(c => [c.name, { fps: c.fps, loop: c.loop, count: c.frames.length }])),
  };
  const assetPath = path.join(outDir, `${name}.asset.json`);
  fs.writeFileSync(assetPath, JSON.stringify(assetJson, null, 2));
  files.push(`${name}.asset.json`);
}

function cmdClips(args) {
  const specPath = args._[1];
  let spec = null;
  let name = 'shared_clips';
  if (specPath) {
    if (!fs.existsSync(specPath)) fail(args, `Spec not found: ${specPath}`);
    spec = JSON.parse(fs.readFileSync(specPath, 'utf8'));
    name = (spec.name || path.basename(specPath, '.rig3d.json')).replace(/[^a-zA-Z0-9_-]/g, '_');
  }
  const { merged, sources } = resolveClips(spec, !args['no-shared-clips']);
  const list = Object.entries(merged).map(([cname, c]) => {
    const fps = Number(c.fps || 10);
    const length = Number(c.length || 1);
    const frames = Math.max(2, Math.round(length * fps));
    return {
      name: cname,
      source: sources[cname],
      fps,
      loop: c.loop !== false,
      length,
      frames,
      ...(c.label ? { label: c.label } : {}),
    };
  });
  if (args.json) {
    console.log(JSON.stringify({ ok: true, name, count: list.length, clips: list }));
  } else {
    console.log(`Clips (${name}, ${list.length}):`);
    for (const c of list) {
      const lbl = c.label ? ` (${c.label})` : '';
      console.log(`  - ${c.name}${lbl}: ${c.frames}f @ ${c.fps}fps, ${c.length}s, loop=${c.loop} [${c.source}]`);
    }
  }
}

function packAtlasEntries(entries, size, args) {
  const totalFrames = entries.reduce((s, e) => s + e.framesRGBA.length, 0);
  const maxCols = Math.floor(MAX_ATLAS_DIM / size);
  const maxRows = Math.floor(MAX_ATLAS_DIM / size);
  if (maxCols < 1 || maxRows < 1) {
    fail(args, `Frame size ${size}px exceeds max atlas dimension ${MAX_ATLAS_DIM}px`);
  }
  if (totalFrames > maxCols * maxRows) {
    fail(args, `Atlas exceeds ${MAX_ATLAS_DIM}x${MAX_ATLAS_DIM} limit: need ${totalFrames} frames at ${size}px (max ${maxCols * maxRows})`);
  }

  const targetCols = Math.ceil(Math.sqrt(totalFrames));
  const minCols = Math.ceil(totalFrames / maxRows);
  const cols = Math.min(maxCols, Math.max(minCols, Math.max(8, targetCols)));
  const rows = Math.ceil(totalFrames / cols);

  const atlasW = cols * size;
  const atlasH = rows * size;
  const atlasBuf = new Uint8Array(atlasW * atlasH * 4);
  const clipsMeta = [];

  let cursor = 0;
  for (const e of entries) {
    const framesMeta = [];
    for (const fr of e.framesRGBA) {
      const c = cursor % cols;
      const r = Math.floor(cursor / cols);
      const x = c * size;
      const y = r * size;
      blit(atlasBuf, atlasW, atlasH, fr, size, size, x, y);
      framesMeta.push({ x, y });
      cursor++;
    }
    clipsMeta.push({
      name: e.name,
      fps: e.fps,
      loop: e.loop,
      frames: framesMeta,
    });
  }
  return { atlasBuf, atlasW, atlasH, clipsMeta };
}

function cmdRender(args) {
  const specPath = args._[1];
  if (!specPath || !fs.existsSync(specPath)) {
    fail(args, 'Usage: node rig3d.mjs render <spec.rig3d.json> --out <dir>');
  }
  const spec = JSON.parse(fs.readFileSync(specPath, 'utf8'));

  // 1. Strict spec validation (bones, materials, own clip pose bones)
  const specErrors = validateRig3DSpec(spec);
  if (specErrors.length) {
    fail(args, `Invalid rig spec (${specErrors.length} error(s)): ${specErrors[0]}`, specErrors);
  }

  const { merged: allClips, missingByClip } = resolveClips(spec, !args['no-shared-clips']);

  // 2. Validate requested clips
  const requestedClips = args.clip && args.clip !== 'all'
    ? String(args.clip).split(',').map(s => s.trim()).filter(Boolean)
    : Object.keys(allClips);
  if (!requestedClips.length) {
    fail(args, 'No clips available to render.');
  }
  const missingClips = requestedClips.filter(c => !allClips[c]);
  if (missingClips.length) {
    const valid = Object.keys(allClips).join(', ');
    fail(args, `Unknown clip(s): ${missingClips.join(', ')}. Valid: ${valid}`);
  }
  const boneErrors = [];
  const allMissingBones = new Set();
  for (const cname of requestedClips) {
    if (missingByClip[cname]?.length) {
      missingByClip[cname].forEach(b => allMissingBones.add(b));
      boneErrors.push(`clip "${cname}": missing bone(s) ${missingByClip[cname].join(', ')}`);
    }
  }
  if (boneErrors.length) {
    fail(args, `Missing bone(s) for shared clip(s): ${[...allMissingBones].join(', ')}. Add those bones or pass --no-shared-clips.`, boneErrors);
  }

  // 3. Validate requested angles (default: all 8 directions)
  const requestedAngles = args['clip-angles']
    ? String(args['clip-angles']).split(',').map(s => s.trim()).filter(Boolean)
    : ANGLES_8.map(([l]) => l);
  const invalidAngles = requestedAngles.filter(a => !ANGLES_8.some(([l]) => l === a));
  if (invalidAngles.length) {
    fail(args, `Unknown angle(s): ${invalidAngles.join(', ')}. Valid: ${ANGLES_8.map(([l]) => l).join(', ')}`);
  }
  const clipAngles = requestedAngles.map(a => ANGLES_8.find(([l]) => l === a));

  const name = (spec.name || path.basename(specPath, '.rig3d.json')).replace(/[^a-zA-Z0-9_-]/g, '_');
  const outDir = path.resolve(args.out || `.sprite-work/${name}_3d`);
  fs.mkdirSync(outDir, { recursive: true });

  const size = Number(args.size || spec.canvas?.size || 64);
  const pitch = args.pitch !== undefined ? Number(args.pitch) : (spec.canvas?.pitch ?? 18);
  const scale = args.scale ? Number(args.scale) : (spec.canvas?.scale ? spec.canvas.scale * (size / (spec.canvas.size || 64)) : size / 44);
  const noGif = !!args['no-gif'];
  const emitMasks = !!args.masks;
  const emitGodot = !!args.godot;
  const files = [];

  // 4. Render 8-direction showcase sheet (rest/idle frame 0)
  const dirFrames = ANGLES_8.map(([label, yaw]) => ({
    label,
    yaw,
    frame: renderRig3DFrame(spec, { size, yaw, pitch, scale, pose: sampleClipPose(allClips.idle, 0) }),
  }));

  const dBuf = new Uint8Array(size * 8 * size * 4);
  fillChecker(dBuf, size * 8, size, Math.max(4, size >> 3));
  dirFrames.forEach((d, i) => blit(dBuf, size * 8, size, d.frame.rgba, size, size, i * size, 0));
  fs.writeFileSync(path.join(outDir, 'preview_8dir.png'), encodePNG(dBuf, size * 8, size));
  files.push('preview_8dir.png');

  if (emitMasks) {
    const mBuf = new Uint8Array(size * 8 * size * 4);
    ANGLES_8.forEach(([, yaw], i) => {
      const fr = renderRig3DFrame(spec, { size, yaw, pitch, scale, mask: true, pose: sampleClipPose(allClips.idle, 0) });
      blit(mBuf, size * 8, size, fr.rgba, size, size, i * size, 0);
    });
    fs.writeFileSync(path.join(outDir, 'preview_8dir_mask.png'), encodePNG(mBuf, size * 8, size));
    files.push('preview_8dir_mask.png');
  }

  // 5. Render clips (all 8 angles by default)
  const atlasEntries = [
    { name: 'turnaround_8dir', fps: 6, loop: true, framesRGBA: dirFrames.map(d => d.frame.rgba) },
  ];

  for (const cname of requestedClips) {
    const clip = allClips[cname];
    const fps = Number(args.fps || clip.fps || 10);
    const len = clip.length || 1;
    const nFrames = Math.max(2, Math.round(len * fps));
    const stripBuf = new Uint8Array(nFrames * size * clipAngles.length * size * 4);
    fillChecker(stripBuf, nFrames * size, clipAngles.length * size, Math.max(4, size >> 3));

    clipAngles.forEach(([label, yaw], rowIdx) => {
      const framesRGBA = [];
      for (let fi = 0; fi < nFrames; fi++) {
        const t = (fi / nFrames) * len;
        const pose = sampleClipPose(clip, t);
        const fr = renderRig3DFrame(spec, { size, yaw, pitch, scale, pose });
        framesRGBA.push(fr.rgba);
        blit(stripBuf, nFrames * size, clipAngles.length * size, fr.rgba, size, size, fi * size, rowIdx * size);
      }
      atlasEntries.push({
        name: `${cname}_${label}`,
        fps,
        loop: clip.loop !== false,
        framesRGBA,
      });
      if (!noGif && GIF_ANGLES.has(label)) {
        const gifName = `preview_${cname}_${label}.gif`;
        fs.writeFileSync(path.join(outDir, gifName), encodeGif(framesRGBA, size, size, framesRGBA.map(() => Math.round(1000 / fps))));
        files.push(gifName);
      }
    });

    const pName = `preview_${cname}.png`;
    fs.writeFileSync(path.join(outDir, pName), encodePNG(stripBuf, nFrames * size, clipAngles.length * size));
    files.push(pName);
  }

  // 6. Pack atlas into <= 4096x4096 grid
  const { atlasBuf, atlasW, atlasH, clipsMeta } = packAtlasEntries(atlasEntries, size, args);
  fs.writeFileSync(path.join(outDir, 'atlas.png'), encodePNG(atlasBuf, atlasW, atlasH));
  files.push('atlas.png');

  const anchor = dirFrames[0]?.frame.anchor || [Math.round(size / 2), size - 6];
  const meta = {
    format: 'studio-rig3d',
    version: '1.0',
    name,
    size,
    pitch,
    anchor,
    angles: ANGLES_8.map(([l]) => l),
    atlas: { path: 'atlas.png', width: atlasW, height: atlasH },
    clips: clipsMeta,
  };
  fs.writeFileSync(path.join(outDir, 'rig3d.json'), JSON.stringify(meta, null, 2));
  files.push('rig3d.json');

  if (emitGodot) {
    writeGodot4Pack(outDir, name, size, anchor, atlasW, atlasH, clipsMeta, files);
  }

  const report = { ok: true, name, size, pitch, atlas: [atlasW, atlasH], clips: clipsMeta.length, files };
  if (args.json) console.log(JSON.stringify(report));
  else console.log(`Rig3D OK: ${name} (${size}px, atlas ${atlasW}x${atlasH}, ${clipsMeta.length} clips) -> ${outDir}`);
}

function cmdSelftest() {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'rig3d-selftest-'));
  const results = [];
  const check = (n, ok, d = '') => {
    results.push(!!ok);
    console.log(`${ok ? 'OK  ' : 'FAIL'} ${n}${d ? ': ' + d : ''}`);
  };
  try {
    const selfPath = fileURLToPath(import.meta.url);
    const preset = path.join(HERE, 'presets', 'fisherman_alabaster.rig3d.json');
    const out = path.join(tmp, 'fisherman');
    cmdRender({ _: ['render', preset], out, size: '64', 'no-gif': true, godot: true, masks: true, json: false });
    const files = fs.readdirSync(out);
    const meta = JSON.parse(fs.readFileSync(path.join(out, 'rig3d.json'), 'utf8'));
    const maxDimOk = meta.atlas.width <= MAX_ATLAS_DIM && meta.atlas.height <= MAX_ATLAS_DIM;
    const all8Walk = ['S', 'SE', 'E', 'NE', 'N', 'NW', 'W', 'SW'].every(d => meta.clips.some(c => c.name === `walk_${d}`));
    check('preset fisherman 8-dir + clips (atlas <= 4096)', files.includes('preview_8dir.png') && files.includes('atlas.png') && files.includes('rig3d.json') && maxDimOk && all8Walk, `${meta.atlas.width}x${meta.atlas.height}, ${meta.clips.length} clips`);
    check('ID mask output', files.includes('preview_8dir_mask.png'), 'preview_8dir_mask.png');
    const tscnText = fs.readFileSync(path.join(out, files.find(f => f.endsWith('.tscn'))), 'utf8');
    check('Godot 4 export (.tres/.tscn/.asset.json, autoplay idle_S)', files.some(f => f.endsWith('.tres')) && files.some(f => f.endsWith('.asset.json')) && tscnText.includes('autoplay = "idle_S"') && tscnText.includes('animation = &"idle_S"'), 'idle_S');
    const fmCheck = JSON.parse(fs.readFileSync(preset, 'utf8'));
    check('fisherman fishing_cast loop=false', fmCheck.clips.fishing_cast.loop === false, 'one-shot');

    // Check clips listing command
    const clipsOut = execFileSync(process.execPath, [selfPath, 'clips', preset, '--json'], { encoding: 'utf8' });
    const clipsJson = JSON.parse(clipsOut);
    check('clips command (10 shared clips)', clipsJson.ok && clipsJson.count >= 10, `${clipsJson.count} clips`);

    // Check strict error on unknown clip
    let clipFailed = false;
    try {
      execFileSync(process.execPath, [selfPath, 'render', preset, '--out', path.join(tmp, 'bad'), '--clip', 'no_such_clip', '--no-gif', '--json'], { stdio: 'pipe' });
    } catch { clipFailed = true; }
    check('rejects unknown clip name', clipFailed, 'exit non-zero');

    // Check direction mapping: E faces right (+X), W faces left (-X)
    const dirMap = Object.fromEntries(ANGLES_8);
    const dirOk = dirMap.S === 0 && dirMap.SE === 315 && dirMap.E === 270 && dirMap.NE === 225 &&
                  dirMap.N === 180 && dirMap.NW === 135 && dirMap.W === 90 && dirMap.SW === 45;
    check('direction mapping (E=270, W=90, SE/SW, NE/NW)', dirOk, 'S/SE/E/NE/N/NW/W/SW');

    // Check GIF generation only emits S and E
    const gifDir = path.join(tmp, 'gif_check');
    cmdRender({ _: ['render', preset], out: gifDir, size: '64', clip: 'walk', 'no-gif': false, json: false });
    const gifs = fs.readdirSync(gifDir).filter(f => f.endsWith('.gif')).sort();
    check('GIF only for S and E', gifs.length === 2 && gifs[0] === 'preview_walk_E.gif' && gifs[1] === 'preview_walk_S.gif', gifs.join(', '));

    // Check no frame touches cell edges across ALL clips x 8 angles on both presets
    const edgeHits = [];
    const checkBBox = (rgba, w, h) => {
      let minX = w, minY = h, maxX = -1, maxY = -1;
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (rgba[(y * w + x) * 4 + 3] > 0) {
        if (x < minX) minX = x; if (y < minY) minY = y; if (x > maxX) maxX = x; if (y > maxY) maxY = y;
      }
      return maxX < 0 ? null : { minX, minY, maxX, maxY };
    };
    for (const pf of ['fisherman_alabaster.rig3d.json', 'survivor_vn.rig3d.json']) {
      const sp = JSON.parse(fs.readFileSync(path.join(HERE, 'presets', pf), 'utf8'));
      const { merged: spClips } = resolveClips(sp, true);
      const sz = sp.canvas?.size || 64;
      const pt = sp.canvas?.pitch ?? 18;
      const sc = sp.canvas?.scale ?? (sz / 44);
      for (const [cn, cl] of Object.entries(spClips)) {
        const nf = Math.max(2, Math.round((cl.length || 1) * (cl.fps || 10)));
        for (const [lbl, yaw] of ANGLES_8) {
          for (let fi = 0; fi < nf; fi++) {
            const bb = checkBBox(renderRig3DFrame(sp, { size: sz, yaw, pitch: pt, scale: sc, pose: sampleClipPose(cl, (fi / nf) * (cl.length || 1)) }).rgba, sz, sz);
            if (bb && (bb.minX <= 0 || bb.maxX >= sz - 1 || bb.minY <= 0 || bb.maxY >= sz - 1)) {
              edgeHits.push(`${sp.name}:${cn}:${lbl}#${fi}`);
            }
          }
        }
      }
    }
    check('no frames touch cell edges (both presets x 8 dirs)', edgeHits.length === 0, edgeHits.length ? edgeHits.slice(0, 5).join(', ') : '0 hits');

    // Check unknown shape type rejected (e.g. "elipsoid")
    const badTypeSpec = path.join(tmp, 'bad_type.rig3d.json');
    const baseSpec = JSON.parse(fs.readFileSync(preset, 'utf8'));
    baseSpec.shapes[0].type = 'elipsoid';
    fs.writeFileSync(badTypeSpec, JSON.stringify(baseSpec));
    let typeFailed = false;
    let typeMsg = '';
    try {
      execFileSync(process.execPath, [selfPath, 'render', badTypeSpec, '--out', path.join(tmp, 'bt'), '--no-gif', '--json'], { encoding: 'utf8', stdio: 'pipe' });
    } catch (err) {
      typeFailed = true;
      typeMsg = String(err.stdout || err.stderr || '');
    }
    check('rejects unknown shape type (elipsoid)', typeFailed && typeMsg.includes('unknown shape type'), 'exit non-zero');

    // Check missing bones rejected for shared clips (1-bone spec)
    const oneBoneSpec = path.join(tmp, 'one_bone.rig3d.json');
    fs.writeFileSync(oneBoneSpec, JSON.stringify({
      format: 'studio-rig3d', name: 'one_bone',
      materials: { m: { base: '#FF0000' } },
      bones: [{ id: 'hips', parent: null, pos: [0, 10, 0] }],
      shapes: [{ bone: 'hips', type: 'sphere', radius: 3, material: 'm' }],
    }));
    let boneFailed = false;
    let boneMsg = '';
    try {
      execFileSync(process.execPath, [selfPath, 'render', oneBoneSpec, '--out', path.join(tmp, 'ob'), '--no-gif', '--json'], { encoding: 'utf8', stdio: 'pipe' });
    } catch (err) {
      boneFailed = true;
      boneMsg = String(err.stdout || err.stderr || '');
    }
    check('rejects 1-bone spec missing shared clip bones', boneFailed && boneMsg.includes('torso') && boneMsg.includes('missing'), 'reports missing bones');
  } catch (e) {
    check('rig3d render', false, e.message);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
  const ok = results.filter(Boolean).length;
  console.log(`SELFTEST ${ok === results.length ? 'OK' : 'FAIL'} ${ok}/${results.length}`);
  process.exit(ok === results.length ? 0 : 1);
}

const args = parseArgs(process.argv.slice(2));
const cmd = args._[0];
if (cmd === 'render') cmdRender(args);
else if (cmd === 'clips') cmdClips(args);
else if (cmd === 'selftest') cmdSelftest();
else {
  console.log('Usage:\n  node rig3d.mjs render <spec.rig3d.json> --out <dir> [--size 64] [--pitch 18] [--clip all|walk] [--clip-angles S,E,...] [--masks] [--godot] [--no-gif] [--no-shared-clips] [--json]\n  node rig3d.mjs clips [spec.rig3d.json] [--no-shared-clips] [--json]\n  node rig3d.mjs selftest');
  process.exit(cmd ? 1 : 0);
}
