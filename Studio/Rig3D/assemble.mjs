#!/usr/bin/env node
/**
 * assemble.mjs — Token-saving Rig3D Spec Assembler (0 npm dependencies).
 * Ghép khung xương chuẩn (rigs/*.rig.json) + danh sách clip rời (clips/.../*.json)
 * + file patch chỉ chứa materials/shapes/overrides thành <asset>.rig3d.json hoàn chỉnh.
 *
 * Usage:
 *   node assemble.mjs --rig rigs/humanoid.rig.json --clips clips/humanoid/idle.json,clips/humanoid/walk.json --patch hero.patch.json --out hero.rig3d.json
 *   node assemble.mjs --rig rigs/fish.rig.json --clips-dir clips/fish --patch koi.patch.json --out koi.rig3d.json
 */
import fs from 'node:fs';
import path from 'node:path';
import { validateRig3DSpec } from './lib/raster3d.mjs';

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

const args = parseArgs(process.argv.slice(2));
if (!args.rig || !args.out) {
  console.error('Usage: node assemble.mjs --rig <base.rig.json> [--clips a.json,b.json] [--clips-dir dir] [--patch patch.json] [--out out.rig3d.json]');
  process.exit(1);
}

const rig = JSON.parse(fs.readFileSync(path.resolve(args.rig), 'utf8'));
const spec = {
  format: 'studio-rig3d',
  version: '1.0',
  name: rig.name || path.basename(args.out, '.rig3d.json'),
  description: rig.description || '',
  useSharedClips: rig.useSharedClips !== undefined ? rig.useSharedClips : false,
  canvas: rig.canvas || { size: 64, pitch: 20, scale: 1.24 },
  outline: rig.outline || '#161224',
  materials: { ...(rig.materials || {}) },
  bones: [...(rig.bones || [])],
  shapes: [...(rig.shapes || [])],
  clips: { ...(rig.clips || {}) },
};

const clipFiles = [];
if (args['clips-dir']) {
  const dir = path.resolve(args['clips-dir']);
  for (const f of fs.readdirSync(dir).sort()) {
    if (f.endsWith('.json')) clipFiles.push(path.join(dir, f));
  }
}
if (args.clips) {
  for (const p of String(args.clips).split(',').map(s => s.trim()).filter(Boolean)) {
    clipFiles.push(path.resolve(p));
  }
}

for (const cf of clipFiles) {
  const cdata = JSON.parse(fs.readFileSync(cf, 'utf8'));
  const cname = cdata.name || path.basename(cf, '.json');
  const { name: _drop, ...clipBody } = cdata;
  spec.clips[cname] = clipBody;
}

if (args.patch) {
  const patch = JSON.parse(fs.readFileSync(path.resolve(args.patch), 'utf8'));
  if (patch.name) spec.name = patch.name;
  if (patch.description) spec.description = patch.description;
  if (patch.useSharedClips !== undefined) spec.useSharedClips = patch.useSharedClips;
  if (patch.canvas) spec.canvas = { ...spec.canvas, ...patch.canvas };
  if (patch.outline) spec.outline = patch.outline;
  if (patch.materials) spec.materials = { ...spec.materials, ...patch.materials };
  if (Array.isArray(patch.extraBones)) {
    const map = new Map(spec.bones.map(b => [b.id, b]));
    for (const b of patch.extraBones) map.set(b.id, b);
    spec.bones = [...map.values()];
  }
  if (Array.isArray(patch.bones)) spec.bones = patch.bones;
  if (Array.isArray(patch.shapes)) spec.shapes = patch.shapes;
  else if (Array.isArray(patch.extraShapes)) spec.shapes.push(...patch.extraShapes);
  if (patch.clips) spec.clips = { ...spec.clips, ...patch.clips };
}

const errs = validateRig3DSpec(spec);
if (errs.length) {
  console.error('Assemble validation errors:', errs);
  process.exit(1);
}

const outPath = path.resolve(args.out);
fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, JSON.stringify(spec, null, 2) + '\n');
console.log(JSON.stringify({ ok: true, out: outPath, name: spec.name, bones: spec.bones.length, shapes: spec.shapes.length, clips: Object.keys(spec.clips) }));
