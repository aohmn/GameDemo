#!/usr/bin/env node
/**
 * Pixel2D v2 — Agent-Native Pixel-Art CLI (Node.js 22, Pure ESM, 0 npm deps).
 *
 * Commands:
 *   render <spec.pixel2d.json> [--out dir] [--scale 4] [--godot] [--critique] [--json]
 *   validate <spec.pixel2d.json> [--json]
 *   doctor <spec.pixel2d.json> [--json]
 *   fix <spec.pixel2d.json> [--out file] [--json]
 *   catalog [--json]
 *   assemble --template <file> [--palette <id>] [--patch <file>] [--out <file>] [--json]
 *   slice <sheet.png> --cell <WxH> [--out dir] [--json]
 *   recolor <in.png> --map <json> [--out file] [--json]
 *   selftest [--json]
 */

import fs from 'node:fs';
import path from 'node:path';
import {
  PixelGrid,
  assembleSpec,
  catalog,
  fixGridIssues,
  fixSpec,
  parseAndValidateSpec,
  renderSpec,
} from './engine/index.js';
import { decodePNG, encodePNG } from './lib/png.mjs';
import { encodeGIF } from './lib/gif.mjs';

function parseArgs(argv) {
  const positional = [];
  const flags = {};
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a.startsWith('--')) {
      const key = a.slice(2);
      const next = argv[i + 1];
      if (!next || next.startsWith('--')) {
        flags[key] = true;
      } else {
        flags[key] = next;
        i++;
      }
    } else {
      positional.push(a);
    }
  }
  return { positional, flags };
}

function emit(payload, jsonMode, humanText) {
  if (jsonMode) {
    process.stdout.write(JSON.stringify(payload, null, 2) + '\n');
  } else if (humanText) {
    process.stdout.write(humanText + '\n');
  } else {
    process.stdout.write(JSON.stringify(payload, null, 2) + '\n');
  }
}

function readJson(filePath) {
  return fs.readFileSync(path.resolve(filePath), 'utf8');
}

function writeGridPng(filePath, grid) {
  fs.writeFileSync(filePath, encodePNG(grid.w, grid.h, grid.toRGBA()));
}

function runRender(specPath, flags) {
  const jsonMode = Boolean(flags.json);
  const raw = readJson(specPath);
  const val = parseAndValidateSpec(raw);
  if (!val.ok) {
    emit({ ok: false, command: 'render', errors: val.errors, warnings: val.warnings }, jsonMode);
    process.exit(1);
  }

  const res = renderSpec(val.normalized);
  if (!res.ok) {
    emit({ ok: false, command: 'render', errors: res.errors }, jsonMode);
    process.exit(1);
  }

  const scale = Math.max(1, Math.min(16, Number(flags.scale) || 4));
  const outDir = path.resolve(flags.out || path.join(path.dirname(specPath), `${res.name}_out`));
  fs.mkdirSync(outDir, { recursive: true });

  const files = [];
  const atlasPath = path.join(outDir, 'atlas.png');
  writeGridPng(atlasPath, res.atlas);
  files.push(atlasPath);

  const previewName =
    res.kind === 'autotile' ? 'preview_3x3.png' : res.kind === 'ui9slice' ? 'preview_ui.png' : 'preview.png';
  const previewPath = path.join(outDir, previewName);
  const previewGrid =
    res.kind === 'sprite' ? res.frames[0].toCheckerPreview(scale, true) : res.frames[0].scale(scale);
  writeGridPng(previewPath, previewGrid);
  files.push(previewPath);

  if (res.animated && res.frames.length > 1) {
    const gifPath = path.join(outDir, 'preview.gif');
    const scaledFrames = res.frames.map((f) => f.scale(scale));
    fs.writeFileSync(gifPath, encodeGIF(scaledFrames, { fps: res.fps }));
    files.push(gifPath);
  }

  if (res.kind === 'autotile' && res.variants) {
    const strip = new PixelGrid(res.variants[0].w * res.variants.length, res.variants[0].h);
    res.variants.forEach((v, i) => strip.blit(v, i * v.w, 0));
    const vPath = path.join(outDir, 'variants.png');
    writeGridPng(vPath, strip);
    files.push(vPath);
  }

  if (flags.godot && res.godot) {
    const tresName =
      res.kind === 'autotile' ? 'tileset.tres' : res.kind === 'ui9slice' ? 'stylebox.tres' : 'sprite.tres';
    const tresPath = path.join(outDir, tresName);
    fs.writeFileSync(tresPath, res.godot, 'utf8');
    files.push(tresPath);
  }

  const metaPath = path.join(outDir, 'pixel2d.json');
  const metaPayload = { ...res.meta, critique: res.critique, files: files.map((f) => path.basename(f)) };
  fs.writeFileSync(metaPath, JSON.stringify(metaPayload, null, 2) + '\n', 'utf8');
  files.push(metaPath);

  const payload = {
    ok: true,
    command: 'render',
    name: res.name,
    kind: res.kind,
    outDir,
    files,
    score: res.critique.score,
    grade: res.critique.grade,
    ...(flags.critique ? { critique: res.critique } : { warningCount: res.critique.warnings.length }),
  };
  emit(
    payload,
    jsonMode,
    `Rendered ${res.kind} "${res.name}" -> ${outDir} (score ${res.critique.score}/100 [${res.critique.grade}], ${files.length} files)`
  );
}

function runValidate(specPath, flags, includeCritique = false) {
  const jsonMode = Boolean(flags.json);
  const val = parseAndValidateSpec(readJson(specPath));
  if (!val.ok) {
    emit(
      { ok: false, command: includeCritique ? 'doctor' : 'validate', errors: val.errors, warnings: val.warnings },
      jsonMode
    );
    process.exit(1);
  }
  const res = renderSpec(val.normalized);
  if (!res.ok) {
    emit({ ok: false, command: includeCritique ? 'doctor' : 'validate', errors: res.errors }, jsonMode);
    process.exit(1);
  }
  const payload = {
    ok: res.critique.ok,
    command: includeCritique ? 'doctor' : 'validate',
    name: res.name,
    score: res.critique.score,
    grade: res.critique.grade,
    stats: res.critique.stats,
    metrics: res.critique.metrics,
    warnings: [...val.warnings, ...res.critique.warnings],
  };
  emit(
    payload,
    jsonMode,
    `${res.name}: ${res.critique.score}/100 (${res.critique.grade}) — ${payload.warnings.length} warning(s)` +
      (payload.warnings.length
        ? '\n' + payload.warnings.map((w) => `  [${w.code}] ${w.message} -> ${w.hint}`).join('\n')
        : '')
  );
}

function runFix(specPath, flags) {
  const jsonMode = Boolean(flags.json);
  const val = parseAndValidateSpec(readJson(specPath));
  if (!val.ok) {
    emit({ ok: false, command: 'fix', errors: val.errors }, jsonMode);
    process.exit(1);
  }
  const before = renderSpec(val.normalized);
  const specFixed = fixSpec(val.normalized, before.critique);
  const afterSpecRender = renderSpec(specFixed.spec);
  const gridFixed = fixGridIssues(afterSpecRender.frames[0]);

  if (flags.out) {
    fs.writeFileSync(path.resolve(flags.out), JSON.stringify(specFixed.spec, null, 2) + '\n', 'utf8');
  }

  emit(
    {
      ok: true,
      command: 'fix',
      actions: [...specFixed.actions, ...gridFixed.fixes],
      scoreBefore: before.critique.score,
      scoreAfter: afterSpecRender.critique.score,
      out: flags.out ? path.resolve(flags.out) : null,
      spec: specFixed.spec,
    },
    jsonMode,
    `Fixed ${specPath}: ${before.critique.score} -> ${afterSpecRender.critique.score} (${
      [...specFixed.actions, ...gridFixed.fixes].join('; ') || 'already clean'
    })`
  );
}

function runAssemble(flags) {
  const jsonMode = Boolean(flags.json);
  if (!flags.template) {
    emit({ ok: false, command: 'assemble', error: 'Missing --template <file>' }, jsonMode);
    process.exit(1);
  }
  const tpl = JSON.parse(readJson(flags.template));
  const patch = flags.patch ? JSON.parse(readJson(flags.patch)) : undefined;
  const merged = assembleSpec(tpl, flags.palette, patch);
  if (flags.out) {
    fs.writeFileSync(path.resolve(flags.out), JSON.stringify(merged, null, 2) + '\n', 'utf8');
  }
  emit({ ok: true, command: 'assemble', out: flags.out || null, spec: merged }, jsonMode);
}

function runSlice(sheetPath, flags) {
  const jsonMode = Boolean(flags.json);
  const cellSpec = String(flags.cell || '16x16').toLowerCase().split('x').map(Number);
  const cw = cellSpec[0] || 16;
  const ch = cellSpec[1] || cw;
  const { width, height, rgba } = decodePNG(fs.readFileSync(path.resolve(sheetPath)));
  const sheet = PixelGrid.fromRGBA(width, height, rgba);
  const outDir = path.resolve(flags.out || `${sheetPath}_slices`);
  fs.mkdirSync(outDir, { recursive: true });
  const cols = Math.floor(width / cw);
  const rows = Math.floor(height / ch);
  const files = [];
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const f = sheet.crop(c * cw, r * ch, cw, ch);
      const fp = path.join(outDir, `frame_${r * cols + c}.png`);
      writeGridPng(fp, f);
      files.push(fp);
    }
  }
  emit({ ok: true, command: 'slice', count: files.length, cell: [cw, ch], files }, jsonMode);
}

function runRecolor(inPath, flags) {
  const jsonMode = Boolean(flags.json);
  const map = flags.map ? JSON.parse(flags.map) : {};
  const { width, height, rgba } = decodePNG(fs.readFileSync(path.resolve(inPath)));
  const grid = PixelGrid.fromRGBA(width, height, rgba).recolor(map);
  const outPath = path.resolve(flags.out || inPath.replace(/\.png$/i, '_recolored.png'));
  writeGridPng(outPath, grid);
  emit({ ok: true, command: 'recolor', out: outPath, colors: grid.uniqueColors().length }, jsonMode);
}

function runSelftest(flags) {
  const jsonMode = Boolean(flags.json);
  const cat = catalog();
  const failures = [];
  let minScore = 100;
  let tested = 0;

  for (const r of cat.recipes) {
    tested++;
    const res = renderSpec({ kind: 'sprite', recipe: r.id });
    if (!res.ok) {
      failures.push({ id: r.id, error: 'Failed to render recipe' });
      continue;
    }
    if (res.critique.score < minScore) minScore = res.critique.score;
    if (res.critique.score < 80) {
      failures.push({ id: r.id, score: res.critique.score, warnings: res.critique.warnings });
    }
    // Round-trip PNG encode/decode test on sword & campfire
    if (r.id === 'sword' || r.id === 'campfire') {
      const png = encodePNG(res.atlas.w, res.atlas.h, res.atlas.toRGBA());
      const dec = decodePNG(png);
      if (dec.width !== res.atlas.w || dec.height !== res.atlas.h) {
        failures.push({ id: r.id, error: 'PNG round-trip dimension mismatch' });
      }
      if (res.animated) {
        const gif = encodeGIF(res.frames, { fps: res.fps });
        if (gif.subarray(0, 6).toString('ascii') !== 'GIF89a') {
          failures.push({ id: r.id, error: 'Invalid GIF header' });
        }
      }
    }
  }

  for (const s of cat.surfaces) {
    tested++;
    const res = renderSpec({ kind: 'autotile', surface: s.id, mode: 47 });
    if (!res.ok || res.meta.tileCount !== 47) {
      failures.push({ id: `autotile:${s.id}`, error: '47-tile blob mismatch' });
    }
  }

  for (const t of cat.uiThemes) {
    tested++;
    const res = renderSpec({ kind: 'ui9slice', theme: t.id });
    if (!res.ok) failures.push({ id: `ui:${t.id}`, error: 'UI 9-slice failed' });
  }

  const ok = failures.length === 0;
  emit(
    { ok, command: 'selftest', tested, minRecipeScore: minScore, failures },
    jsonMode,
    `SELFTEST ${ok ? 'OK' : 'FAILED'}: ${tested} assets tested, min recipe score ${minScore}/100, ${failures.length} failure(s)`
  );
  if (!ok) process.exit(1);
}

// ── Main entry ──
const { positional, flags } = parseArgs(process.argv.slice(2));
const cmd = positional[0] || 'help';

if (cmd === 'catalog') {
  const cat = catalog();
  emit(
    cat,
    Boolean(flags.json),
    `Pixel2D v2 Catalog: ${cat.recipes.length} recipes, ${cat.surfaces.length} surfaces, ${cat.uiThemes.length} UI themes, ${cat.palettes.length} palettes`
  );
} else if (cmd === 'render' && positional[1]) {
  runRender(positional[1], flags);
} else if (cmd === 'validate' && positional[1]) {
  runValidate(positional[1], flags, false);
} else if (cmd === 'doctor' && positional[1]) {
  runValidate(positional[1], flags, true);
} else if (cmd === 'fix' && positional[1]) {
  runFix(positional[1], flags);
} else if (cmd === 'assemble') {
  runAssemble(flags);
} else if (cmd === 'slice' && positional[1]) {
  runSlice(positional[1], flags);
} else if (cmd === 'recolor' && positional[1]) {
  runRecolor(positional[1], flags);
} else if (cmd === 'selftest') {
  runSelftest(flags);
} else {
  emit(
    {
      ok: true,
      usage: [
        'node cli/pixel2d.mjs render <spec.pixel2d.json> [--out dir] [--scale 4] [--godot] [--critique] [--json]',
        'node cli/pixel2d.mjs validate <spec.pixel2d.json> [--json]',
        'node cli/pixel2d.mjs doctor <spec.pixel2d.json> [--json]',
        'node cli/pixel2d.mjs fix <spec.pixel2d.json> [--out fixed.pixel2d.json] [--json]',
        'node cli/pixel2d.mjs catalog [--json]',
        'node cli/pixel2d.mjs assemble --template a.json [--palette rpg_16bit] [--patch p.json] [--out out.json]',
        'node cli/pixel2d.mjs slice sheet.png --cell 16x16 [--out dir]',
        'node cli/pixel2d.mjs recolor in.png --map \'{"#7684a3":"#cf892b"}\' [--out out.png]',
        'node cli/pixel2d.mjs selftest [--json]',
      ],
    },
    Boolean(flags.json)
  );
}
