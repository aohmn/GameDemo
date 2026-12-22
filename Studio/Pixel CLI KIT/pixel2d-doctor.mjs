#!/usr/bin/env node
/**
 * Pixel2D v2 — Standalone Quality Doctor CLI.
 * Usage: node cli/pixel2d-doctor.mjs <spec.pixel2d.json> [--json]
 */

import fs from 'node:fs';
import path from 'node:path';
import { parseAndValidateSpec, renderSpec } from './engine/index.js';

const args = process.argv.slice(2);
const jsonMode = args.includes('--json');
const specPath = args.find((a, i) => !a.startsWith('--') && !(i === 0 && (a === 'check' || a === 'doctor')));

if (!specPath) {
  const err = { ok: false, error: 'Usage: node cli/pixel2d-doctor.mjs <spec.pixel2d.json> [--json]' };
  process.stdout.write(JSON.stringify(err, null, 2) + '\n');
  process.exit(1);
}

const val = parseAndValidateSpec(fs.readFileSync(path.resolve(specPath), 'utf8'));
if (!val.ok) {
  process.stdout.write(JSON.stringify({ ok: false, errors: val.errors, warnings: val.warnings }, null, 2) + '\n');
  process.exit(1);
}

const res = renderSpec(val.normalized);
if (!res.ok) {
  process.stdout.write(JSON.stringify({ ok: false, errors: res.errors }, null, 2) + '\n');
  process.exit(1);
}

const out = {
  ok: res.critique.ok,
  name: res.name,
  score: res.critique.score,
  grade: res.critique.grade,
  stats: res.critique.stats,
  metrics: res.critique.metrics,
  warnings: [...val.warnings, ...res.critique.warnings],
};

if (jsonMode) {
  process.stdout.write(JSON.stringify(out, null, 2) + '\n');
} else {
  console.log(`${out.name} — ${out.score}/100 [${out.grade}]`);
  console.log(`  colors: ${out.stats.colors}/${out.stats.colorBudget} | contrast: ${out.stats.contrastRange}% | orphans: ${out.stats.orphans} | edgeTouch: ${out.stats.edgeTouches}`);
  for (const w of out.warnings) {
    console.log(`  [${w.code}] ${w.message}\n    fix: ${w.hint}`);
  }
}
