#!/usr/bin/env node
/**
 * rig3d-doctor.mjs — Auto-audit proportions, 0 edge hits, eye Z-clearance, held-item grip alignment & 3D FK grip solver.
 * Commands:
 *   node rig3d-doctor.mjs check <spec.rig3d.json> [--size 64] [--json]
 *   node rig3d-doctor.mjs solve-grip <spec.rig3d.json> --clip fishing_cast --bone rodBase --local 0,-0.1,-1.5 [--write]
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { computeBoneMatrices, renderRig3DFrame, sampleClipPose, validateRig3DSpec } from './lib/raster3d.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ANGLES_8 = [['S', 0], ['SE', 315], ['E', 270], ['NE', 225], ['N', 180], ['NW', 135], ['W', 90], ['SW', 45]];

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

function resolveAllClips(spec) {
  const sharedPath = path.join(HERE, 'lib', 'shared_clips.json');
  const shared = spec.useSharedClips !== false && fs.existsSync(sharedPath)
    ? JSON.parse(fs.readFileSync(sharedPath, 'utf8'))
    : {};
  return { ...shared, ...(spec.clips || {}) };
}

function cmdCheck(args) {
  const specPath = args._[1];
  if (!specPath || !fs.existsSync(specPath)) {
    console.error('Usage: node rig3d-doctor.mjs check <spec.rig3d.json> [--size 64] [--json]');
    process.exit(1);
  }
  const spec = JSON.parse(fs.readFileSync(specPath, 'utf8'));
  const schemaErrors = validateRig3DSpec(spec);
  const warnings = [];
  const fixes = [];

  // 1. Check shape sizes & eye visibility
  for (let i = 0; i < (spec.shapes || []).length; i++) {
    const s = spec.shapes[i];
    if (s.type === 'capsule' && Math.min(s.r0 || 1, s.r1 || 1) < 0.18) {
      warnings.push(`shapes[${i}] (${s.bone}): thin radius < 0.18 may vanish at 64x64`);
      fixes.push(`Increase r0/r1 on ${s.bone} to >= 0.22`);
    }
    if (s.type === 'eye') {
      const ex = s.pos?.[0] || 0;
      const ey = s.pos?.[1] || 0;
      const ez = s.pos?.[2] || 0;
      const headShapes = spec.shapes.filter(h => h.bone === s.bone && h !== s && (h.type === 'ellipsoid' || h.type === 'sphere'));
      for (const hs of headShapes) {
        if (!(hs.material || '').toLowerCase().includes('hair')) continue;
        const hx = hs.pos?.[0] || 0, hy = hs.pos?.[1] || 0, hz = hs.pos?.[2] || 0;
        const rx = hs.radius?.[0] || 0, ry = hs.radius?.[1] || 0, rz = hs.radius?.[2] || 0;
        const xOverlap = Math.abs(ex - hx) < rx * 0.85;
        const yOverlap = Math.abs(ey - hy) < ry * 0.72;
        if (xOverlap && yOverlap && hz + rz > ez + 0.15) {
          warnings.push(`eye at (${ex},${ey},${ez}) may be occluded by hair ellipsoid at y=${hy}`);
          fixes.push(`Move eye pos[2] forward by +0.15 or pull hair pos[2] back`);
        }
      }
    }
  }

  // 2. Check all clips x 8 dirs bounding boxes & edge hits
  const clips = resolveAllClips(spec);
  const size = Number(args.size || spec.canvas?.size || 64);
  const pitch = spec.canvas?.pitch ?? 20;
  const scale = spec.canvas?.scale ? spec.canvas.scale * (size / (spec.canvas.size || 64)) : size / 44;

  let edgeHits = 0;
  const clipBounds = {};
  const edgeExamples = [];
  let gMinX = size, gMaxX = -1, gMinY = size, gMaxY = -1;

  for (const [cname, clip] of Object.entries(clips)) {
    if (!clip?.keys?.length) continue;
    const nFrames = Math.max(2, Math.round((clip.length || 1) * (clip.fps || 10)));
    let cHits = 0, minX = size, maxX = -1, minY = size, maxY = -1;
    for (let fi = 0; fi < nFrames; fi++) {
      const pose = sampleClipPose(clip, (fi / nFrames) * (clip.length || 1));
      for (const [lbl, yaw] of ANGLES_8) {
        const res = renderRig3DFrame(spec, { pose, size, yaw, pitch, scale });
        for (let y = 0; y < size; y++) {
          for (let x = 0; x < size; x++) {
            if (res.rgba[(y * size + x) * 4 + 3] > 0) {
              if (x === 0 || x === size - 1 || y === 0 || y === size - 1) {
                cHits++;
                edgeHits++;
                if (edgeExamples.length < 12) edgeExamples.push(`${cname}:${lbl}#${fi} (${x},${y})`);
              }
              if (x < minX) minX = x; if (x > maxX) maxX = x;
              if (y < minY) minY = y; if (y > maxY) maxY = y;
              if (x < gMinX) gMinX = x; if (x > gMaxX) gMaxX = x;
              if (y < gMinY) gMinY = y; if (y > gMaxY) gMaxY = y;
            }
          }
        }
      }
    }
    clipBounds[cname] = { frames: nFrames, edgeHits: cHits, minX, maxX, minY, maxY };
    if (cHits > 0) {
      fixes.push(`Clip "${cname}" hits cell edge (${cHits}px, bbox ${minX}..${maxX} x ${minY}..${maxY}). Tuck extended limb/tool rotX/rotY or reduce canvas.scale slightly.`);
    }
  }

  // 3. Check proportion ratio (rest frame)
  const restClip = clips.idle || Object.values(clips)[0];
  const fillW = gMaxX >= 0 ? (gMaxX - gMinX + 1) / size : 0;
  const fillH = gMaxY >= 0 ? (gMaxY - gMinY + 1) / size : 0;
  if (fillH < 0.35 && fillW < 0.35) {
    warnings.push(`Model is very small in frame (${Math.round(fillH * 100)}% H). Consider increasing canvas.scale.`);
    fixes.push(`Multiply canvas.scale by ~${(0.58 / Math.max(fillH, fillW, 0.1)).toFixed(2)}`);
  }

  // 4. Held-item grip check on fishing_cast / fishing_reel if both foreL and rodBase exist
  const hasTwoHandCheck = spec.bones.some(b => b.id === 'foreL') && spec.bones.some(b => b.id === 'rodBase');
  const gripDistances = {};
  if (hasTwoHandCheck) {
    for (const cname of ['fishing_cast', 'fishing_reel']) {
      const c = clips[cname];
      if (!c?.keys?.length) continue;
      let maxD = 0;
      for (const k of c.keys) {
        const mats = computeBoneMatrices(spec.bones, k.pose);
        const mr = mats.get('rodBase');
        const ml = mats.get('foreL');
        if (!mr || !ml) continue;
        const target = [mr[8] * -1.5 + mr[12], mr[9] * -1.5 + mr[13], mr[10] * -1.5 + mr[14]];
        const handL = [ml[4] * -5.2 + ml[8] * 0.7 + ml[12], ml[5] * -5.2 + ml[9] * 0.7 + ml[13], ml[6] * -5.2 + ml[10] * 0.7 + ml[14]];
        const d = Math.hypot(handL[0] - target[0], handL[1] - target[1], handL[2] - target[2]);
        if (d > maxD) maxD = d;
      }
      gripDistances[cname] = +maxD.toFixed(2);
      if (maxD > 1.2) {
        warnings.push(`Two-handed grip gap in "${cname}" is ${maxD.toFixed(2)} units.`);
        fixes.push(`Run: node rig3d-doctor.mjs solve-grip ${specPath} --clip ${cname} --write`);
      }
    }
  }

  const report = {
    ok: schemaErrors.length === 0 && edgeHits === 0,
    name: spec.name,
    size,
    clipsChecked: Object.keys(clipBounds).length,
    schemaErrors,
    edgeHits,
    edgeExamples,
    overallBBox: { minX: gMinX, maxX: gMaxX, minY: gMinY, maxY: gMaxY },
    gripDistances,
    warnings,
    fixes,
    clipBounds,
  };

  if (args.json) console.log(JSON.stringify(report, null, 2));
  else {
    console.log(`Doctor [${spec.name}]: ok=${report.ok}, edgeHits=${edgeHits}, bbox=${gMinX}..${gMaxX} x ${gMinY}..${gMaxY}`);
    if (schemaErrors.length) console.log('Schema errors:', schemaErrors);
    if (edgeExamples.length) console.log('Edge hit samples:', edgeExamples.join(', '));
    if (warnings.length) console.log('Warnings:', warnings);
    if (fixes.length) console.log('Suggested fixes:', fixes);
  }
  if (!report.ok) process.exit(1);
}

function cmdSolveGrip(args) {
  const specPath = args._[1];
  const clipName = args.clip || 'fishing_cast';
  const targetBone = args.bone || 'rodBase';
  const localStr = args.local || '0,-0.1,-1.5';
  const localPt = localStr.split(',').map(Number);

  if (!specPath || !fs.existsSync(specPath)) {
    console.error('Usage: node rig3d-doctor.mjs solve-grip <spec.rig3d.json> --clip fishing_cast --bone rodBase --local 0,-0.1,-1.5 [--write]');
    process.exit(1);
  }
  const spec = JSON.parse(fs.readFileSync(specPath, 'utf8'));
  const clip = spec.clips?.[clipName];
  if (!clip) {
    console.error(`Clip "${clipName}" not found in spec.clips`);
    process.exit(1);
  }

  const solved = [];
  for (const k of clip.keys) {
    const mats = computeBoneMatrices(spec.bones, k.pose);
    const mt = mats.get(targetBone);
    if (!mt) continue;
    const tgt = [
      mt[0] * localPt[0] + mt[4] * localPt[1] + mt[8] * localPt[2] + mt[12],
      mt[1] * localPt[0] + mt[5] * localPt[1] + mt[9] * localPt[2] + mt[13],
      mt[2] * localPt[0] + mt[6] * localPt[1] + mt[10] * localPt[2] + mt[14],
    ];
    let best = { d: 999, ax: 0, ay: 0, az: 0, fx: 0 };
    const pTest = JSON.parse(JSON.stringify(k.pose));
    pTest.armL = pTest.armL || { rot: [0, 0, 0] };
    pTest.foreL = pTest.foreL || { rot: [0, 0, 0] };

    for (let ax = -155; ax <= 15; ax += 8) {
      for (let ay = -55; ay <= 20; ay += 8) {
        for (let az = -36; az <= 18; az += 8) {
          for (let fx = -75; fx <= 0; fx += 8) {
            pTest.armL.rot = [ax, ay, az];
            pTest.foreL.rot = [fx, 0, 0];
            const ml = computeBoneMatrices(spec.bones, pTest).get('foreL');
            const hl = [ml[4] * -5.2 + ml[8] * 0.7 + ml[12], ml[5] * -5.2 + ml[9] * 0.7 + ml[13], ml[6] * -5.2 + ml[10] * 0.7 + ml[14]];
            const d = Math.hypot(hl[0] - tgt[0], hl[1] - tgt[1], hl[2] - tgt[2]);
            if (d < best.d) best = { d, ax, ay, az, fx };
          }
        }
      }
    }
    for (let ax = best.ax - 6; ax <= best.ax + 6; ax++) {
      for (let ay = best.ay - 6; ay <= best.ay + 6; ay++) {
        for (let az = best.az - 6; az <= best.az + 6; az++) {
          for (let fx = best.fx - 6; fx <= best.fx + 6; fx++) {
            pTest.armL.rot = [ax, ay, az];
            pTest.foreL.rot = [fx, 0, 0];
            const ml = computeBoneMatrices(spec.bones, pTest).get('foreL');
            const hl = [ml[4] * -5.2 + ml[8] * 0.7 + ml[12], ml[5] * -5.2 + ml[9] * 0.7 + ml[13], ml[6] * -5.2 + ml[10] * 0.7 + ml[14]];
            const d = Math.hypot(hl[0] - tgt[0], hl[1] - tgt[1], hl[2] - tgt[2]);
            if (d < best.d) best = { d, ax, ay, az, fx };
          }
        }
      }
    }
    k.pose.armL = { ...(k.pose.armL || {}), rot: [best.ax, best.ay, best.az] };
    k.pose.foreL = { ...(k.pose.foreL || {}), rot: [best.fx, 0, 0] };
    solved.push({ t: k.t, armL: [best.ax, best.ay, best.az], foreL: [best.fx, 0, 0], dist: +best.d.toFixed(3) });
  }

  if (args.write) {
    fs.writeFileSync(specPath, JSON.stringify(spec, null, 2) + '\n');
  }
  console.log(JSON.stringify({ ok: true, clip: clipName, written: !!args.write, solved }, null, 2));
}

const args = parseArgs(process.argv.slice(2));
const cmd = args._[0];
if (cmd === 'check') cmdCheck(args);
else if (cmd === 'solve-grip') cmdSolveGrip(args);
else {
  console.log('Usage:\n  node rig3d-doctor.mjs check <spec.rig3d.json> [--size 64] [--json]\n  node rig3d-doctor.mjs solve-grip <spec.rig3d.json> --clip fishing_cast --bone rodBase --local 0,-0.1,-1.5 [--write]');
  process.exit(1);
}
