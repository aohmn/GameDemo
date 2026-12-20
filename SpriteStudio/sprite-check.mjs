#!/usr/bin/env node
// sprite-check.mjs — CLI kiểm tra & xuất sprite-agent dùng chính bộ vẽ trong Sprite Studio 3.0.
// Mô-đun: ./lib/{png,checks,export,godot-tools,parity}.mjs (0 dependency ngoài Node).
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { encodePNG, writeContactSheetPNG } from './lib/png.mjs';
import {
  REQ_LM, checkPaletteContrast, findStrayPixels, cleanStrayPixels,
  __cliQuadInfo, __cliCheckBoxyMetrics, loadPalettePreset, checkBufferAgainstPreset, listPresets
} from './lib/checks.mjs';
import { runExportFrames, runExportPack } from './lib/export.mjs';
import { checkGdAspectRatios, findDefaultMapDir, writeScenePreviewPNG, PREVIEW_THEMES } from './lib/godot-tools.mjs';
import { runParityCheck } from './lib/parity.mjs';

const args = process.argv.slice(2);
const valFlags = new Set(['--ascii', '--html', '--skin', '--cols', '--scale', '--compare', '--export-pack', '--export-frames', '--split-clips', '--pad', '--source-dir', '--res-path', '--palette', '--map-dir', '--theme', '--ref-sprite', '--check-gd', '--max-colors', '--export-icon', '--config']);
const has = k => args.includes(k);
const arg = k => {
  const i = args.indexOf(k);
  return i >= 0 && i + 1 < args.length && !args[i + 1].startsWith('--') ? args[i + 1] : null;
};
const optPngFlag = k => {
  const i = args.indexOf(k);
  return i >= 0 && i + 1 < args.length && /\.png$/i.test(args[i + 1]) ? args[i + 1] : null;
};

if (has('--help') || has('-h')) {
  console.log([
    'Dùng: node sprite-check.mjs file1.json [file2.json ...] [tùy chọn]',
    '  --quiet                Thu gọn log (chỉ in lỗi/cảnh báo/PACK/tóm tắt)',
    '  --json                 Xuất kết quả gọn dạng JSON cho AI CLI',
    '  --clean-stray          Tự xóa cụm pixel rác cô lập 1–2px ngoài rìa khi kiểm/xuất',
    '  --no-budget            Tắt giới hạn RAM/pixel an toàn (mặc định 32 MiB/240 frame/256 layer)',
    '  --config <file.json>   Chỉ định file cấu hình project (mặc định tự dò sprite-studio.config.json)',
    '  --list-presets         Liệt kê bảng màu & mẫu sẵn có trong presets/',
    '  --compare <file>       So sánh đồng bộ anchor/footY với file khác',
    '  --ascii <frame>        Xem trước frame dạng ký tự ASCII',
    '  --png [out.png]        Xuất contact sheet PNG (--cols N --scale N)',
    '  --skin <tên>           Kiểm tra riêng 1 skin  |  --all-skins  Xuất mọi skin vào 1 sheet',
    '  --post | --raw         Ép bật hậu kỳ mặc định hoặc tắt hậu kỳ',
    '  --palette <ref>        So màu theo preset trong presets/ (vd: fantasy_hd2d, retro_16) hoặc file .json',
    '  --max-colors <N>       Giảm màu Median-Cut khi xuất (hoặc --quantize = 32 màu)',
    '  --alpha-scissor        Cắt cứng alpha theo ngưỡng 0.5 giống Godot/shader cutout',
    '  --export-pack <dir>    Xuất sheet + asset.json + .tres + .zip (--pad N --cols N --scale N',
    '                         --dedupe --tscn --export-icon [frame] --export-sockets --export-all-skins',
    '                         --max-colors N --alpha-scissor --no-godot --godot-only --no-zip --no-source',
    '                         --source-dir <dir> --res-path res://...)',
    '  --export-frames <dir>  Xuất từng frame PNG trong suốt rời (--scale N)',
    '  --split-clips <dir>    Tách mỗi animation thành 1 file PNG riêng (<name>_<clip>.png) + _clips.json',
    '  --check-gd <file.gd>   Quét lỗi bóp lệch tỉ lệ Vector2/PNG >5% trong GDScript',
    '  --preview-scene [out]  Ghép cảnh soi tỉ lệ 1280×720 (--theme studio|grass|desert|dungeon|water',
    '                         --map-dir <dir> --ref-sprite <file.png>)  [alias: --preview-map]',
    '  --verify-parity        Kiểm tra đồng bộ 20/20 hàm giữa HTML và CLI',
    '  --html <file>          Chỉ định file Sprite-Studio*.html'
  ].join('\n'));
  process.exit(0);
}

const files = [];
for (let i = 0; i < args.length; i++) {
  const cur = args[i];
  if (cur === '--compare') {
    if (i + 1 < args.length && !args[i + 1].startsWith('--')) files.push(args[++i]);
    continue;
  }
  if (cur === '--png' || cur === '--preview-map' || cur === '--preview-scene') {
    if (i + 1 < args.length && !args[i + 1].startsWith('--') && /\.png$/i.test(args[i + 1])) i++;
    continue;
  }
  if (cur === '--export-icon') {
    if (i + 1 < args.length && /^\d+$/.test(args[i + 1])) i++;
    continue;
  }
  if (valFlags.has(cur)) { i++; continue; }
  if (cur.startsWith('--')) continue;
  files.push(cur);
}

const here = path.dirname(fileURLToPath(import.meta.url));
if (has('--list-presets')) {
  const { palettes, templates } = listPresets(here);
  console.log('Bảng màu (presets/*.palette.json):');
  for (const p of palettes) console.log(`  - ${p.name}${p.description ? ` — ${p.description}` : ''}`);
  console.log('\nMẫu sprite/template:');
  for (const t of templates) console.log(`  - ${t.name} (${t.file})`);
  console.log('\nChủ đề soi cảnh (--theme): ' + Object.keys(PREVIEW_THEMES).join(', '));
  process.exit(0);
}

const findProjectConfig = () => {
  const explicit = arg('--config');
  if (explicit) {
    if (!fs.existsSync(explicit)) return null;
    try { return { data: JSON.parse(fs.readFileSync(explicit, 'utf8')), dir: path.dirname(path.resolve(explicit)) }; } catch { return null; }
  }
  let dir = path.resolve(files[0] ? path.dirname(path.resolve(files[0])) : process.cwd());
  while (true) {
    const cand = path.join(dir, 'sprite-studio.config.json');
    if (fs.existsSync(cand)) {
      try { return { data: JSON.parse(fs.readFileSync(cand, 'utf8')), dir }; } catch { return null; }
    }
    const parent = path.dirname(dir);
    if (parent === dir) return null;
    dir = parent;
  }
};
const projCfg = findProjectConfig();
const cfg = projCfg?.data || {};
const cfgPath = p => p ? (path.isAbsolute(p) ? p : path.resolve(projCfg.dir, p)) : null;

const verifyParityMode = has('--verify-parity');
const previewMapMode = has('--preview-map') || has('--preview-scene');
const checkGdFile = arg('--check-gd');
if (!files.length && !verifyParityMode && !previewMapMode && !checkGdFile) {
  console.log('Dùng: node sprite-check.mjs file1.json [file2.json] [cờ...]  (xem thêm: --help)');
  process.exit(2);
}

const htmlFlag = arg('--html');
const rendererJsPath = path.join(here, 'lib', 'renderer.js');
const helpersJsPath = path.join(here, 'web', 'godot-helpers.js');

const findHtml = () => {
  if (htmlFlag) return htmlFlag;
  const c = [...fs.readdirSync(here), ...fs.readdirSync('.')]
    .filter(f => /^Sprite-Studio.*\.html$/i.test(f) || f === 'index.html')
    .sort()
    .reverse();
  return c.map(f => fs.existsSync(path.join(here, f)) ? path.join(here, f) : f)
    .find(f => fs.existsSync(f) && fs.readFileSync(f, 'utf8').includes('/*RS*/')) || null;
};

const jsonMode = has('--json');
const cleanStrayMode = has('--clean-stray');
const noBudget = has('--no-budget');
const MAX_PIXEL_BYTES = 32 * 1024 * 1024;
const MAX_FRAMES = 240;
const MAX_LAYERS = 256;
const jsonErrors = [];
const jsonWarnings = [];
const jsonFiles = [];
let err = 0;
let warnCount = 0;
const bad = m => { err++; jsonErrors.push(m); if (!jsonMode) console.log('LỖI  ' + m); };
const warn = m => { warnCount++; jsonWarnings.push(m); if (!jsonMode) console.log('CẢNH BÁO ' + m); };

if (verifyParityMode) {
  let paritySrc = null;
  if (!htmlFlag && fs.existsSync(helpersJsPath)) paritySrc = fs.readFileSync(helpersJsPath, 'utf8');
  else {
    const h = findHtml();
    if (h) paritySrc = fs.readFileSync(h, 'utf8');
  }
  if (!paritySrc) {
    console.log('Không tìm thấy web/godot-helpers.js hoặc file HTML để kiểm tra parity.');
    process.exit(2);
  }
  runParityCheck(paritySrc, bad);
  console.log(err ? `\n=> ${err} lỗi parity.` : '\n=> OK, HTML & CLI đồng bộ 100%.');
  process.exit(err ? 1 : 0);
}

let rendererSrc = null;
if (!htmlFlag && fs.existsSync(rendererJsPath)) {
  rendererSrc = fs.readFileSync(rendererJsPath, 'utf8');
} else {
  const h = findHtml();
  if (h) rendererSrc = fs.readFileSync(h, 'utf8');
}
if (!rendererSrc || !rendererSrc.includes('/*RS*/')) {
  console.log('Không tìm thấy lib/renderer.js hoặc Sprite-Studio*.html. Dùng --html <đường dẫn>.');
  process.exit(2);
}

const blk = rendererSrc.slice(rendererSrc.indexOf('/*RS*/'), rendererSrc.indexOf('/*RE*/'));
const { ht, __comp, __compLayers, __tileCheck, __post, __renderRig, __xf, __xfMat } =
  new Function(blk + ';return{ht,__comp,__compLayers,__tileCheck,__post,__renderRig,__xf,__xfMat}')();

const forcePost = has('--post');
const rawOnly = has('--raw');
const quiet = has('--quiet') || jsonMode;
const skName = arg('--skin');
const allSkins = has('--all-skins') || has('--export-all-skins');
const exportAllSkins = has('--export-all-skins');
const paletteFlag = arg('--palette') || cfg.defaultPalette || null;

const fileSummaries = [];
const exportJobs = [];
const sheetFrames = [];

for (const file of files) {
  if (!fs.existsSync(file)) { bad(`Không tìm thấy file: ${file}`); continue; }
  if (files.length > 1 && !quiet) console.log(`\n=== Kiểm tra: ${file} ===`);
  const txt = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '').trim().replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/, '');
  let J;
  try { J = JSON.parse(txt); }
  catch (e) {
    try { J = JSON.parse(txt.replace(/,\s*([}\]])/g, '$1')); console.log('! JSON có dấu phẩy thừa (tool vẫn tự sửa được)'); }
    catch { bad(`${file}: LỖI JSON: ${e.message}`); continue; }
  }

  if (J.format !== 'sprite-agent') bad('format phải là "sprite-agent"');
  if (J.style !== undefined && !['pixel-art', 'semi-hd'].includes(J.style)) bad('style phải là "pixel-art" hoặc "semi-hd"');
  const W = J.width, H = J.height;
  if (!Number.isInteger(W) || !Number.isInteger(H) || W < 8 || H < 8 || W > 1024 || H > 1024) {
    bad('width/height phải là số nguyên 8..1024'); continue;
  }
  if (!J.anchor || !Number.isFinite(J.anchor.x) || !Number.isFinite(J.anchor.y)) bad('thiếu anchor {x,y}');
  if (!Array.isArray(J.frames) || !J.frames.length) { bad('thiếu frames[]'); continue; }
  if (!noBudget) {
    const totalLayers = J.frames.reduce((s, fr) => s + (Array.isArray(fr?.layers) && fr.layers.length ? fr.layers.length : 1), 0);
    const estBytes = W * H * 4 * totalLayers;
    if (J.frames.length > MAX_FRAMES) { bad(`Vượt giới hạn Android: ${J.frames.length} > ${MAX_FRAMES} frame (dùng --no-budget để bỏ qua)`); continue; }
    if (totalLayers > MAX_LAYERS) { bad(`Vượt giới hạn Android: ${totalLayers} > ${MAX_LAYERS} layer (dùng --no-budget để bỏ qua)`); continue; }
    if (estBytes > MAX_PIXEL_BYTES) { bad(`Vượt giới hạn RAM Android: ~${(estBytes / 1048576).toFixed(1)} MiB > 32 MiB (dùng --no-budget để bỏ qua)`); continue; }
  }

  const checkPal = (pl, lb) => {
    if (pl === undefined) return;
    if (!pl || typeof pl !== 'object' || Array.isArray(pl)) { bad(`${lb} phải là object {token:"#RRGGBB"}`); return; }
    for (const [k, v] of Object.entries(pl)) if (typeof v !== 'string') bad(`${lb}.${k} phải là chuỗi màu`);
  };
  checkPal(J.palette, 'palette');
  if (J.skins !== undefined) {
    if (!J.skins || typeof J.skins !== 'object' || Array.isArray(J.skins)) bad('skins phải là object {tênSkin:{token:"#RRGGBB"}}');
    else for (const [sn, sp] of Object.entries(J.skins)) checkPal(sp, `skins.${sn}`);
  }
  const basePal = Object.assign({}, J.palette);
  const skinEntries = (J.skins && typeof J.skins === 'object' && !Array.isArray(J.skins)) ? Object.entries(J.skins) : [];
  if (skName && !J.skins?.[skName]) bad(`Không tìm thấy skin "${skName}" trong J.skins`);

  const palPrefix = files.length > 1 ? `${path.basename(file)} ` : '';
  checkPaletteContrast(basePal, `${palPrefix}Palette`, J.designSpec, null, warn);
  for (const [sn, sp] of skinEntries) {
    if (sp && typeof sp === 'object' && !Array.isArray(sp)) {
      checkPaletteContrast(Object.assign({}, basePal, sp), `${palPrefix}Skin "${sn}"`, J.designSpec, sn, warn);
    }
  }

  const variants = (allSkins && skinEntries.length)
    ? [{ name: 'default', pal: basePal }, ...skinEntries.filter(([, sp]) => sp && typeof sp === 'object' && !Array.isArray(sp)).map(([sn, sp]) => ({ name: sn, pal: Object.assign({}, basePal, sp) }))]
    : (skName && J.skins?.[skName]
        ? [{ name: skName, pal: Object.assign({}, basePal, J.skins[skName]) }]
        : [{ name: 'default', pal: basePal }]);
  if (allSkins && !skinEntries.length) {
    warn('Đã truyền --all-skins nhưng JSON không có J.skins; chỉ render bảng màu mặc định');
  }

  const rig = J.skeleton || J.rig;
  if (rig !== undefined) {
    if (!rig || typeof rig !== 'object') bad('skeleton/rig phải là object hoặc mảng xương');
    else {
      const ents = Array.isArray(rig) ? rig.map((v, i) => [String(v?.id || i), v]) : Object.entries(rig);
      if (!ents.length) warn('skeleton/rig đang rỗng');
      for (const [bk, bv] of ents) {
        if (!bv || typeof bv !== 'object' || Array.isArray(bv)) { bad(`skeleton.${bk} phải là object`); continue; }
        checkPal(bv.palette, `skeleton.${bk}.palette`);
        if (bv.parent !== undefined && !Array.isArray(rig) && !(String(bv.parent) in rig)) bad(`skeleton.${bk}: parent "${bv.parent}" không tồn tại`);
      }
    }
  }

  const kind = J.designSpec?.kind || '', isUI = kind === 'ui', isSoft = J.style === 'semi-hd' || kind === 'vfx';
  if (J.designSpec && typeof J.designSpec === 'object' && kind !== 'fish') {
    if (!(kind in REQ_LM)) warn(`designSpec.kind "${kind || 'thiếu'}" chưa được HTML hỗ trợ kiểm tra cấu trúc (có: ${Object.keys(REQ_LM).join(', ')})`);
    else {
      const lms = (J.designSpec.landmarks && typeof J.designSpec.landmarks === 'object') ? J.designSpec.landmarks : {};
      const miss = [];
      for (const nm of REQ_LM[kind]) {
        const v = lms[nm];
        if (!Array.isArray(v) || v.length !== 2 || !v.every(Number.isFinite)) { miss.push(nm); continue; }
        if (v[0] < 0 || v[1] < 0 || v[0] >= W || v[1] >= H) warn(`designSpec.landmarks.${nm} nằm ngoài canvas`);
      }
      if (miss.length) warn(`designSpec.landmarks thiếu: ${miss.join(', ')} (Sprite Studio HTML cũng sẽ cảnh báo; mỗi điểm là [x,y])`);
    }
  }
  const checkStray = ['character', 'prop', 'animal', 'fish', 'shirt', 'pants', 'clothing'].includes(kind) || (!kind && !isSoft && J.style !== 'semi-hd');
  if (isUI && J.designSpec?.slice !== undefined && (!Array.isArray(J.designSpec.slice) || J.designSpec.slice.length !== 4 || !J.designSpec.slice.every(v => Number.isFinite(v) && v >= 0))) {
    bad('designSpec.slice phải là mảng 4 số [top,right,bottom,left]');
  }
  for (const bk of ['hitbox', 'hurtbox']) {
    const b = J.designSpec?.[bk];
    if (b !== undefined) {
      const arr = Array.isArray(b) ? b : [b?.x, b?.y, b?.w, b?.h];
      if (arr.length !== 4 || !arr.every(v => Number.isFinite(v))) bad(`designSpec.${bk} cần [x,y,w,h] hợp lệ`);
    }
  }

  const out = [], charStats = [], skinFrames = [];
  const fileJsonFrames = [];
  const fileStrayInfo = [];
  let fileCleanedPixels = 0;
  const multiVar = variants.length > 1;
  variants.forEach((variant, vi) => {
    const isPrimary = vi === 0;
    const varBufs = [];
    const skTag = multiVar ? ` [skin:${variant.name}]` : '';
    J.frames.forEach((fr, fi) => {
      if (isPrimary) checkPal(fr.palette, `Frame ${fi + 1}.palette`);
      const pal = Object.assign({}, variant.pal, fr.palette);
      const pp = J.pixelPerfect !== undefined ? !!J.pixelPerfect : true;
      const wrp = !!(fr.tileable !== undefined ? fr.tileable : J.tileable);
      const isTile = wrp || kind === 'tile' || kind === 'tilemap';
      const dfs = Object.assign({}, J.defs, fr.defs);
      let rigL = [];
      if (rig && typeof __renderRig === 'function') {
        const wr0 = [];
        try { rigL = __renderRig(J, fr, W, H, pal, pp, wrp, wr0, fi, J.frames.length); } catch (e) { if (isPrimary) bad(`Frame ${fi + 1} skeleton: ${e.message}`); }
        if (isPrimary) wr0.forEach(m => bad(`Frame ${fi + 1} skeleton: ${m}`));
      }
      const rPts = rigL.points || null;
      const rMats = rigL.matrices || null;
      const parsePtRef = ref => {
        if (typeof ref !== 'string' || ref[0] !== '@' || !rPts) return null;
        const m = /^@([^+\-,]+)(?:([+\-]\d*\.?\d+)\s*,\s*([+\-]?\d*\.?\d+))?$/.exec(ref.trim());
        if (!m) return null;
        const base = rPts.get(m[1].trim());
        return base ? [base[0] + (m[2] ? +m[2] : 0), base[1] + (m[3] ? +m[3] : 0)] : null;
      };
      const hasExplicitLayers = Array.isArray(fr.layers) && fr.layers.length;
      const rawLayers = hasExplicitLayers
        ? fr.layers
        : (!rig || fr.commands || fr.draw ? [{
            name: '(frame)',
            id: fr.id, parent: fr.parent, attach: fr.attach, pivot: fr.pivot, rotate: fr.rotate,
            outlineGroup: fr.outlineGroup, mergeParent: fr.mergeParent,
            skipParentOutline: fr.skipParentOutline, noParentOutline: fr.noParentOutline,
            innerOutline: fr.innerOutline,
            autoOutline: fr.autoOutline !== undefined ? fr.autoOutline : (fr.auto_outline !== undefined ? fr.auto_outline : fr.outline),
            hueShift: fr.hueShift !== undefined ? fr.hueShift : fr.hue_shift,
            wavePhase: fr.wavePhase !== undefined ? fr.wavePhase : fr.wave_phase,
            commands: fr.commands || fr.draw || []
          }] : []);
      const renderedLayers = [];
      rawLayers.forEach((L, li) => {
        if (isPrimary && L.blend !== undefined && !['normal', 'multiply', 'screen', 'add', 'overlay'].includes(L.blend)) {
          bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): blend không hợp lệ (${L.blend})`);
        }
        const wr = []; const cmds = L.commands || L.draw || [];
        if (isPrimary && (!Array.isArray(cmds) || !cmds.length)) bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): commands rỗng`);
        const lWavePh = L.wavePhase !== undefined ? L.wavePhase : L.wave_phase;
        const envWave = { frameIndex: fi, frameCount: J.frames.length, phase: lWavePh };
        let px = ht(cmds, W, H, dfs, 0, wr, pal, pp, wrp, void 0, rPts, envWave);
        if (isPrimary) wr.forEach(m => bad(`Frame ${fi + 1}, lớp ${li + 1} (${L.name}): ${m}`));
        if (L.parent && rMats && rMats.has(String(L.parent)) && typeof __xfMat === 'function') {
          px = __xfMat(px, W, H, rMats.get(String(L.parent)), wrp);
        } else if (typeof L.attach === 'string' && L.attach[0] === '@' && typeof __xf === 'function') {
          const p0 = parsePtRef(L.attach);
          if (p0) {
            const pv0 = Array.isArray(L.pivot) ? L.pivot : [0, 0];
            px = __xf(px, W, H, p0[0] - (+pv0[0] || 0), p0[1] - (+pv0[1] || 0), +L.rotate || 0, 1, +pv0[0] || 0, +pv0[1] || 0, false, wrp);
          }
        }
        const ao0 = L.autoOutline !== undefined ? L.autoOutline : (L.auto_outline !== undefined ? L.auto_outline : L.outline);
        const hs0 = L.hueShift !== undefined ? L.hueShift : L.hue_shift;
        renderedLayers.push({
          id: L.id !== undefined ? String(L.id) : undefined,
          name: L.name || `Layer ${li + 1}`,
          parent: L.parent !== undefined ? String(L.parent) : undefined,
          outlineGroup: L.outlineGroup !== undefined ? String(L.outlineGroup) : undefined,
          mergeParent: !!(L.mergeParent || L.skipParentOutline || L.noParentOutline),
          innerOutline: L.innerOutline, autoOutline: ao0, hueShift: hs0,
          visible: L.visible !== false, opacity: L.opacity ?? 1, blend: L.blend || 'normal',
          pixels: px
        });
      });

      let frObj = { clip: fr.clip || '', layers: [...rigL, ...renderedLayers] };
      if (!rawOnly && typeof __post === 'function') {
        const optOv = forcePost
          ? { outline: { mode: 'selective', darken: 0.45, hueShift: true }, innerOutline: true, shade: true, rimLight: true, shadow: true, pixelPerfect: pp }
          : { outline: false, innerOutline: false, shade: false, rimLight: false, shadow: false, pixelPerfect: pp };
        frObj = __post(frObj, W, H, J.anchor, J, optOv);
      }

      const compFn = ls => {
        if (typeof __compLayers === 'function') return __compLayers(ls, W, H);
        const b = new Uint8ClampedArray(W * H * 4);
        ls.forEach(L => {
          if (L.visible === false) return;
          const o = L.opacity ?? 1, px = o < 1 ? new Uint8ClampedArray(L.pixels) : L.pixels;
          if (o < 1) for (let i = 3; i < px.length; i += 4) px[i] = Math.round(px[i] * o);
          __comp(b, px, W, H);
        });
        return b;
      };

      const buf = compFn(frObj.layers);
      const bodyLayers = frObj.layers.filter(l => !/GroundShadow|AutoOutline/i.test(l.name || ''));
      const bodyBuf = bodyLayers.length ? compFn(bodyLayers) : buf;

      let n = 0, x0 = W, x1 = -1, y0 = H, y1 = -1;
      const cs = new Set();
      for (let i = 0; i < buf.length; i += 4) if (buf[i + 3]) {
        n++; const p = i / 4, x = p % W, y = (p - x) / W;
        x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y);
        cs.add(buf[i] << 16 | buf[i + 1] << 8 | buf[i + 2]);
      }
      let by0 = H, by1 = -1;
      for (let i = 0; i < bodyBuf.length; i += 4) if (bodyBuf[i + 3] > 20) {
        const y = Math.floor((i / 4) / W);
        by0 = Math.min(by0, y); by1 = Math.max(by1, y);
      }

      if (isPrimary && !isTile && checkStray && cleanStrayMode) {
        const res = cleanStrayPixels(buf, W, H);
        if (res.cleanedPixels > 0) {
          fileCleanedPixels += res.cleanedPixels;
          if (!quiet) console.log(`CLEAN Frame ${fi + 1}: đã xóa ${res.cleanedPixels}px rác (${res.clusters.length} cụm)`);
        }
      }
      if (isPrimary) out.push(buf);
      varBufs.push(buf);
      sheetFrames.push({ buf, W, H, anchor: J.anchor, clip: fr.clip || '', file, skin: variant.name, fi: fi + 1 });
      if (!n) { if (isPrimary) bad(`Frame ${fi + 1}${skTag}: trống, không có pixel nào`); return; }

      const charY1 = by1 >= 0 ? by1 : y1;
      const charY0 = by1 >= 0 ? by0 : y0;
      if (isPrimary) {
        charStats.push({ fi: fi + 1, charY1, charY0, h: charY1 - charY0 + 1, clip: fr.clip || '' });
        fileJsonFrames.push({ frame: fi + 1, clip: fr.clip || '', pixels: n, coverage: +(100 * n / (W * H)).toFixed(1), bbox: [x0, y0, x1, y1], footY: charY1, colors: cs.size });
      }
      if (!quiet) {
        console.log(`Frame ${fi + 1} [${fr.clip || ''}]${skTag}: ${n}px (${(100 * n / (W * H)).toFixed(1)}% canvas), bbox x${x0}-${x1} y${y0}-${y1} (footY=${charY1}), ${cs.size} màu`);
      }

      if (isPrimary && !isTile && !isUI && (x0 < 2 || y0 < 2 || x1 > W - 3 || y1 > H - 3)) {
        warn(`Frame ${fi + 1}: hình sát mép canvas, nên chừa lề ~4px`);
      }
      const hasPostShade = !!(J.celShade || J.rimLight || J.shade || J.innerOutline || forcePost);
      const palLim = kind === 'character' ? 24 : (kind === 'fishing_rod' || kind === 'fishing_line') ? 12 : isUI ? 40 : 32;
      const skipPal = J.style === 'semi-hd' || ['vfx', 'water', 'lighting'].includes(kind);
      if (!skipPal && cs.size > palLim) warn(`Frame ${fi + 1}${skTag}: ${cs.size} màu — vượt ngưỡng ${palLim} màu cho loại "${kind || 'chưa phân loại'}" (HTML cũng báo mức này)`);
      if (isPrimary && n / (W * H) < (kind === 'vfx' ? 0.01 : 0.03)) warn(`Frame ${fi + 1}: hình quá nhỏ so với canvas`);
      if (isPrimary && isTile && typeof __tileCheck === 'function') {
        const tm = String(J.tileMode || (/^edge_/i.test(J.name || '') ? 'x' : 'xy')).toLowerCase();
        const seams = __tileCheck(buf, W, H).filter(s => {
          if (tm === 'x') return /left|right|ngang|horiz/i.test(s.side || '');
          if (tm === 'y') return /top|bottom|dọc|vert/i.test(s.side || '');
          return true;
        });
        if (seams.length) warn(`Frame ${fi + 1}: mép tile chưa khớp (${seams.map(s => `${s.side} ${s.mismatch}/${s.total}`).join(', ')})`);
      }
      if (isPrimary && !isTile && checkStray) {
        const stray = findStrayPixels(buf, W, H);
        if (stray.length) {
          fileStrayInfo.push({ frame: fi + 1, clusters: stray.map(({ x, y, size }) => ({ x, y, size })) });
          const preview = stray.slice(0, 5).map(s => `(${s.x},${s.y})${s.size > 1 ? `×${s.size}` : ''}`).join(', ');
          warn(`Frame ${fi + 1}: phát hiện ${stray.length} cụm pixel rác cô lập 1–2px ngoài rìa: ${preview}${stray.length > 5 ? ', ...' : ''}`);
        }
      }
      const isFoliage = /^(tree|foliage|bush|plant)$/i.test(kind) || /bamboo|tree|bush|foliage|canopy|leaf|leaves/i.test(J.name || '');
      const isPropKind = kind === 'prop' || isFoliage;
      if (isPrimary && !isTile && !isUI && isPropKind && !/edge_/i.test(J.name || '')) {
        const bm = __cliCheckBoxyMetrics(buf, W, H);
        if (bm && bm.bw >= 12 && bm.bh >= 12) {
          if (isFoliage && (bm.fillRatio > 0.86 || bm.topRun > 0.72 || bm.sideRun > 0.72)) {
            warn(`Frame ${fi + 1} [${kind}]: tán/hình có dáng KHỐI CHỮ NHẬT đặc (fill=${(bm.fillRatio * 100).toFixed(0)}%, cạnh trên=${(bm.topRun * 100).toFixed(0)}%, cạnh bên=${(bm.sideRun * 100).toFixed(0)}%) — nên bo tán và tạo khoảng hở tự nhiên.`);
          } else if (!isFoliage && bm.fillRatio > 0.94 && bm.topRun > 0.8 && bm.sideRun > 0.8) {
            warn(`Frame ${fi + 1} [prop]: hình gần như khối chữ nhật đặc (fill=${(bm.fillRatio * 100).toFixed(0)}%, cạnh trên=${(bm.topRun * 100).toFixed(0)}%, cạnh bên=${(bm.sideRun * 100).toFixed(0)}%) — kiểm tra xem có bị cắt cụt viền/bóng vuông không.`);
          }
        }
      }
      const activePresetRef = paletteFlag || J.palette_preset || J.palettePreset || null;
      if (isPrimary && activePresetRef && (!hasPostShade || fi === 0)) {
        const pr = loadPalettePreset(activePresetRef, here, warn);
        if (pr) checkBufferAgainstPreset(buf, W, H, pr, `Frame ${fi + 1}`, warn);
      }
    });
    if (varBufs.length) skinFrames.push({ skinName: variant.name, frames: varBufs });
  });

  const grounded = charStats.filter(f => !/jump|leap|hop|fly|air|fall|climb|swim|float/i.test(f.clip));
  if (kind === 'character' && grounded.length && Number.isFinite(J.anchor?.y)) {
    const tol = Math.max(3, Math.round(H * 0.05));
    for (const f of grounded) {
      const diff = f.charY1 - J.anchor.y;
      if (Math.abs(diff) > tol) {
        warn(`Frame ${f.fi} [${f.clip}]: đáy chân (y=${f.charY1}) lệch ${diff > 0 ? '+' : ''}${diff}px so với anchor.y (${J.anchor.y}, ngưỡng ±${tol}px)`);
      }
    }
    if (grounded.length > 1) {
      const ys = grounded.map(f => f.charY1);
      const spread = Math.max(...ys) - Math.min(...ys);
      const spreadLim = Math.max(3, Math.round(H * 0.04));
      if (spread > spreadLim) {
        warn(`Đáy chân dao động ${spread}px giữa các frame đứng đất (${Math.min(...ys)}..${Math.max(...ys)}), nhân vật dễ bị trượt/nảy`);
      }
    }
  }

  const ppuInfo = Number(J.designSpec?.ppu || J.ppu) || 32;
  const qi = __cliQuadInfo(W, H, ppuInfo, 1);
  if (!jsonMode) console.log(`GODOT ${path.basename(file)}: canvas=${W}×${H} (tỉ lệ ${qi.aspectRatio}), ppu=${ppuInfo} => quad_size = Vector2(${qi.quadSize[0]}, ${qi.quadSize[1]}), pixel_size = ${qi.pixelSize}`);
  jsonFiles.push({
    file: path.basename(file),
    width: W,
    height: H,
    kind: kind || null,
    style: J.style || 'pixel-art',
    anchor: J.anchor,
    ppu: ppuInfo,
    godot: { quadSize: qi.quadSize, aspectRatio: qi.aspectRatio, pixelSize: qi.pixelSize },
    cleanedStrayPixels: fileCleanedPixels,
    strayPixels: fileStrayInfo,
    frames: fileJsonFrames
  });

  const avgFoot = grounded.length ? grounded.reduce((s, f) => s + f.charY1, 0) / grounded.length : (charStats[0]?.charY1 ?? null);
  const avgH = charStats.length ? charStats.reduce((s, f) => s + f.h, 0) / charStats.length : null;
  fileSummaries.push({ file: path.basename(file), W, H, anchor: J.anchor, kind, avgFoot, avgH });
  if (exportAllSkins && skinFrames.length > 1) {
    for (const sf of skinFrames) exportJobs.push({ file, J, W, H, frames: sf.frames.slice(), skinName: sf.skinName });
  } else if (out.length) {
    exportJobs.push({ file, J, W, H, frames: out.slice(), skinName: variants[0]?.name || 'default' });
  }

  const an = arg('--ascii');
  if (an && file === files[0]) {
    const idx = parseInt(an, 10) - 1;
    const f = out[idx];
    if (!f) bad('Không có frame ' + an);
    else {
      const cols = Math.min(64, W), st = W / cols, rows = Math.round(H / st / 2), pal = new Map(), ch = '#@%&*+=ox-:~^';
      console.log(`\nXem trước frame ${an} (ký tự khác nhau = màu khác nhau, '.' = trong suốt):`);
      for (let r = 0; r < rows; r++) {
        let l = '';
        for (let c = 0; c < cols; c++) {
          const x = Math.min(W - 1, Math.floor((c + 0.5) * st)), y = Math.min(H - 1, Math.floor((r + 0.5) * st * 2)), i = (y * W + x) * 4;
          if (f[i + 3] < 40) { l += '.'; continue; }
          const k = f[i] << 16 | f[i + 1] << 8 | f[i + 2];
          if (!pal.has(k)) pal.set(k, ch[pal.size % ch.length]);
          l += pal.get(k);
        }
        console.log(l);
      }
    }
  }
}

if (fileSummaries.length > 1) {
  if (!quiet) console.log('\n=== So sánh đồng bộ giữa các file ===');
  const base = fileSummaries[0];
  for (let i = 1; i < fileSummaries.length; i++) {
    const cur = fileSummaries[i];
    if (cur.W !== base.W || cur.H !== base.H) {
      warn(`Kích thước canvas lệch giữa ${base.file} (${base.W}×${base.H}) và ${cur.file} (${cur.W}×${cur.H})`);
    }
    if (base.anchor && cur.anchor && (Math.abs(base.anchor.y - cur.anchor.y) > 1 || Math.abs(base.anchor.x - cur.anchor.x) > 2)) {
      warn(`anchor lệch giữa ${base.file} (${base.anchor.x},${base.anchor.y}) và ${cur.file} (${cur.anchor.x},${cur.anchor.y})`);
    }
    if (base.avgFoot !== null && cur.avgFoot !== null) {
      const tol = Math.max(3, Math.round(Math.max(base.H, cur.H) * 0.04));
      const df = Math.abs(base.avgFoot - cur.avgFoot);
      if (df > tol) {
        warn(`Đáy chân (footY) lệch ${df.toFixed(1)}px giữa ${base.file} (tb y=${base.avgFoot.toFixed(1)}) và ${cur.file} (tb y=${cur.avgFoot.toFixed(1)})`);
      }
    }
    if (base.avgH && cur.avgH) {
      const ratio = Math.abs(cur.avgH - base.avgH) / base.avgH;
      if (ratio > 0.14) {
        warn(`Chiều cao nhân vật lệch ${(ratio * 100).toFixed(0)}% giữa ${base.file} (${base.avgH.toFixed(1)}px) và ${cur.file} (${cur.avgH.toFixed(1)}px)`);
      }
    }
  }
}

if (has('--png') && sheetFrames.length) {
  const pngOut = optPngFlag('--png') || files[0].replace(/\.json$/i, '') + '_sheet.png';
  writeContactSheetPNG(sheetFrames, pngOut, { optCols: arg('--cols'), optScale: arg('--scale'), quiet });
}

const exportPackDir = arg('--export-pack') || (cfg.exportDir && has('--export-pack') ? cfgPath(cfg.exportDir) : null);
const exportFramesDir = arg('--export-frames');
if (exportFramesDir && exportJobs.length) runExportFrames(exportFramesDir, exportJobs, arg('--scale'));
const splitClipsDir = arg('--split-clips');
if (splitClipsDir && exportJobs.length) {
  fs.mkdirSync(splitClipsDir, { recursive: true });
  const sc = Math.max(1, Math.min(8, parseInt(arg('--scale') || '1', 10) || 1));
  const cPad = Math.max(0, Math.min(8, parseInt(arg('--pad') || '0', 10) || 0));
  const safeName = s => String(s || 'clip').trim().toLowerCase().replace(/[^a-z0-9_-]+/g, '_').replace(/^_+|_+$/g, '') || 'clip';
  const dirOrder = { S: 0, SE: 1, E: 2, NE: 3, N: 4, NW: 5, W: 6, SW: 7 };
  for (const job of exportJobs) {
    const base = safeName(job.J?.name || path.basename(job.file, '.json'));
    const skinSuf = job.skinName && job.skinName !== 'default' ? '_' + safeName(job.skinName) : '';
    const srcFrames = job.J?.frames || [];
    const animGroups = new Map();
    for (let fi = 0; fi < job.frames.length; fi++) {
      const px = job.frames[fi];
      const meta = srcFrames[fi] || {};
      const rawClip = String(meta.clip || 'idle');
      const dir = String(meta.direction || (/_([senw]{1,2})$/i.exec(rawClip)?.[1] || '')).toUpperCase() || 'DEFAULT';
      const animKey = safeName(meta.anim || rawClip.replace(/_(s|se|e|ne|n|nw|w|sw|south|east|north|west)$/i, '') || 'idle');
      if (!animGroups.has(animKey)) animGroups.set(animKey, new Map());
      const dMap = animGroups.get(animKey);
      if (!dMap.has(dir)) dMap.set(dir, []);
      dMap.get(dir).push(px);
    }
    const manifestClips = {};
    for (const [ak, dMap] of animGroups.entries()) {
      const dirs = [...dMap.keys()].sort((a, b) => (dirOrder[a] ?? 99) - (dirOrder[b] ?? 99));
      const maxCols = Math.max(...dirs.map(d => dMap.get(d).length));
      const fw = job.W * sc;
      const fh = job.H * sc;
      const cw = fw + cPad * 2;
      const ch = fh + cPad * 2;
      const sw = cw * maxCols;
      const sh = ch * dirs.length;
      const buf = new Uint8Array(sw * sh * 4);
      const rowMeta = {};
      dirs.forEach((d, ri) => {
        const dFrames = dMap.get(d);
        rowMeta[d] = { row: ri, frames: dFrames.length };
        dFrames.forEach((px, ci) => {
          if (!px) return;
          const ox = ci * cw + cPad;
          const oy = ri * ch + cPad;
          for (let y = 0; y < job.H; y++) {
            for (let x = 0; x < job.W; x++) {
              const so = (y * job.W + x) * 4;
              const r = px[so], g = px[so + 1], b = px[so + 2], a = px[so + 3];
              if (!a) continue;
              for (let sy = 0; sy < sc; sy++) {
                for (let sx = 0; sx < sc; sx++) {
                  const doff = ((oy + y * sc + sy) * sw + (ox + x * sc + sx)) * 4;
                  buf[doff] = r; buf[doff + 1] = g; buf[doff + 2] = b; buf[doff + 3] = a;
                }
              }
            }
          }
          // Extrude border pixel nếu có --pad N (chống lem viền khi GPU lấy mẫu gần mép)
          if (cPad > 0) {
            for (let p = 1; p <= cPad; p++) {
              for (let x = 0; x < fw; x++) {
                const topSrc = (oy * sw + (ox + x)) * 4;
                const topDst = ((oy - p) * sw + (ox + x)) * 4;
                const botSrc = ((oy + fh - 1) * sw + (ox + x)) * 4;
                const botDst = ((oy + fh - 1 + p) * sw + (ox + x)) * 4;
                buf.copyWithin(topDst, topSrc, topSrc + 4);
                buf.copyWithin(botDst, botSrc, botSrc + 4);
              }
              for (let y = -cPad; y < fh + cPad; y++) {
                const yy = oy + y;
                const lSrc = (yy * sw + ox) * 4;
                const lDst = (yy * sw + (ox - p)) * 4;
                const rSrc = (yy * sw + (ox + fw - 1)) * 4;
                const rDst = (yy * sw + (ox + fw - 1 + p)) * 4;
                buf.copyWithin(lDst, lSrc, lSrc + 4);
                buf.copyWithin(rDst, rSrc, rSrc + 4);
              }
            }
          }
        });
      });
      const fn = `${base}${skinSuf}_${ak}.png`;
      fs.writeFileSync(path.join(splitClipsDir, fn), encodePNG(buf, sw, sh));
      manifestClips[ak] = { file: fn, columns: maxCols, rows: dirs.length, frameWidth: fw, frameHeight: fh, padding: cPad, cellWidth: cw, cellHeight: ch, fps: job.J?.fps || 6, width: sw, height: sh, directions: rowMeta };
    }
    const manifestName = `${base}${skinSuf}_clips.json`;
    fs.writeFileSync(path.join(splitClipsDir, manifestName), JSON.stringify({
      format: 'sprite-studio-clips',
      name: base,
      frameWidth: job.W * sc,
      frameHeight: job.H * sc,
      padding: cPad,
      anchor: { x: (job.J?.anchor?.x ?? Math.floor(job.W / 2)) * sc, y: (job.J?.anchor?.y ?? job.H - 1) * sc },
      clips: manifestClips
    }, null, 2));
    if (!quiet && !jsonMode) console.log(`CLIPS Đã tách ${animGroups.size} file animation vào ${splitClipsDir} (${manifestName})`);
  }
}
const maxColorsArg = arg('--max-colors') || (has('--quantize') ? '32' : (cfg.maxColors ? String(cfg.maxColors) : null));
const iconFrameArg = (() => {
  if (!has('--export-icon')) return false;
  const v = arg('--export-icon');
  return v && /^\d+$/.test(v) ? Math.max(1, parseInt(v, 10)) : 1;
})();
const noGodotOpt = has('--no-godot') || cfg.engine === 'generic';
if (exportPackDir && exportJobs.length) {
  const godotOnly = has('--godot-only');
  runExportPack(exportPackDir, exportJobs, {
    scale: arg('--scale') || (cfg.defaultScale ? String(cfg.defaultScale) : null),
    cols: arg('--cols'),
    padFlag: arg('--pad') ?? (cfg.defaultPad !== undefined ? String(cfg.defaultPad) : null),
    sourceDirOpt: arg('--source-dir') || (cfg.sourceDir ? cfgPath(cfg.sourceDir) : null),
    resPathOverride: arg('--res-path'),
    dedupeOpt: has('--dedupe'),
    tscnOpt: has('--tscn'),
    maxColors: maxColorsArg,
    alphaScissor: has('--alpha-scissor') || !!cfg.alphaScissor,
    iconFrame: iconFrameArg,
    socketsOpt: has('--export-sockets'),
    noGodot: noGodotOpt,
    noZip: has('--no-zip') || godotOnly,
    noSource: has('--no-source') || godotOnly,
    quiet
  }, warn);
}

if (checkGdFile) checkGdAspectRatios(checkGdFile, here, bad, warn);
if (previewMapMode) {
  const mDir = findDefaultMapDir(arg('--map-dir'), here, cfg.mapDir ? cfgPath(cfg.mapDir) : null);
  const outPng = optPngFlag('--preview-scene') || optPngFlag('--preview-map') || (mDir ? path.join(path.dirname(mDir), 'scene_preview.png') : 'scene_preview.png');
  const theme = arg('--theme') || cfg.previewTheme || undefined;
  const refSprite = arg('--ref-sprite') || (cfg.refSprite ? cfgPath(cfg.refSprite) : null);
  writeScenePreviewPNG(mDir, outPng, exportJobs, { theme, refSprite, ppu: cfg.defaultPpu });
}

if (jsonMode) {
  console.log(JSON.stringify({
    ok: err === 0,
    errorCount: err,
    warningCount: warnCount,
    errors: jsonErrors,
    warnings: jsonWarnings,
    files: jsonFiles
  }, null, 2));
} else if (err) console.log(`\n=> ${err} lỗi. Sửa các lệnh nêu trên rồi chạy lại.`);
else if (warnCount && quiet) console.log(`\n=> OK (${warnCount} cảnh báo).`);
else console.log('\n=> OK, không có lỗi.');
process.exit(err ? 1 : 0);
