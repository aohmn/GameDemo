import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { decodePNG } from './png.mjs';
import { encodeGif } from './gif.mjs';
import { motionLint, fmtMotion } from './motion.mjs';

const slug = s => String(s || 'asset').toLowerCase().replace(/[^a-z0-9_-]+/g, '_').replace(/^_+|_+$/g, '') || 'asset';
const value = (args, flag, fallback = null) => { const i=args.indexOf(flag); return i>=0&&args[i+1]&&!args[i+1].startsWith('--')?args[i+1]:fallback; };
const directionOf = f => {
  const d=String(f.direction||'').toUpperCase(); if (['S','SE','E','NE','N','NW','W','SW'].includes(d)) return d;
  const m=/_((?:south|east|north|west)|s|se|e|ne|n|nw|w|sw)$/i.exec(String(f.clip||''));
  return m ? ({south:'S',east:'E',north:'N',west:'W',s:'S',se:'SE',e:'E',ne:'NE',n:'N',nw:'NW',w:'W',sw:'SW'}[m[1].toLowerCase()]||'') : '';
};
const baseClip = f => String(f.anim || f.clip || 'idle').replace(/_(south|east|north|west|s|se|e|ne|n|nw|w|sw)$/i, '') || 'idle';
const run = (script, args) => {
  const r=spawnSync(process.execPath,[script,...args],{encoding:'utf8',maxBuffer:16*1024*1024});
  if (r.error) throw r.error;
  if (r.status !== 0) throw new Error((r.stderr||r.stdout||`${script} exited ${r.status}`).trim());
  return r.stdout;
};

const toHex = (r, g, b, a) => '#' + [r, g, b, ...(a < 255 ? [a] : [])].map(v => v.toString(16).padStart(2, '0')).join('');

function scanlineRects(w, h, colorAt) {
  const cmds = [];
  for (let y = 0; y < h; y++) {
    let x = 0;
    while (x < w) {
      const c = colorAt(x, y);
      if (!c) { x++; continue; }
      let end = x + 1;
      while (end < w && colorAt(end, y) === c) end++;
      cmds.push({ type: 'rect', x, y, w: end - x, h: 1, color: c, fill: true });
      x = end;
    }
  }
  return cmds;
}

function makeSpriteAgentSpec({ name, width, height, fps, anchor, frames }) {
  return {
    format: 'sprite-agent',
    version: 1,
    style: 'pixel-art',
    name,
    width,
    height,
    fps,
    anchor,
    tileable: false,
    autoOutline: false,
    celShade: false,
    innerOutline: false,
    rimLight: false,
    groundShadow: false,
    pixelPerfect: true,
    frames,
  };
}

function convertPixelArtStudioInput(spec, inputPath, baseName) {
  // 1) pixel-art-studio source.json: { canvas: [w, h], palette: {...}, frames: [{ name, duration_ms, rows }] }
  if (Array.isArray(spec.canvas) && Array.isArray(spec.frames) && spec.frames.some(f => Array.isArray(f?.rows))) {
    const [w, h] = spec.canvas.map(Number);
    const pal = spec.palette || {};
    const avgMs = spec.frames.reduce((s, f) => s + (Number(f.duration_ms) || 150), 0) / Math.max(1, spec.frames.length);
    const fps = Math.max(1, Math.round(1000 / avgMs));
    const pv = Array.isArray(spec.pivot) ? spec.pivot : [Math.floor(w / 2), h];
    const frames = spec.frames.map((fr, idx) => {
      const rows = fr.rows || [];
      const cmds = scanlineRects(w, h, (x, y) => {
        const ch = rows[y]?.[x];
        return ch && ch !== '.' && ch !== ' ' && pal[ch] ? pal[ch] : null;
      });
      return {
        clip: fr.clip || fr.name || `frame_${idx + 1}`,
        duration: Math.max(1, Math.round((Number(fr.duration_ms) || avgMs) / (1000 / fps))),
        layers: [{ name: 'Artwork', visible: true, opacity: 1, commands: cmds }],
      };
    });
    return makeSpriteAgentSpec({
      name: slug(spec.name || baseName),
      width: w,
      height: h,
      fps,
      anchor: { x: Number(pv[0]) || Math.floor(w / 2), y: Number(pv[1]) || h },
      frames,
    });
  }

  // 2) pixel-art-studio atlas.json / animation.json: { format: "pixel-art-studio-atlas-v1" | "pixel-art-studio-packed-v1", image, frames }
  if (/^pixel-art-studio-(atlas|packed)-v1$/.test(String(spec.format || '')) && spec.image) {
    const imgPath = path.resolve(path.dirname(inputPath), spec.image);
    if (!fs.existsSync(imgPath)) throw new Error(`Không thấy ảnh atlas: ${imgPath}`);
    const png = decodePNG(fs.readFileSync(imgPath));
    const rawFrames = Array.isArray(spec.frames)
      ? spec.frames
      : Object.entries(spec.frames || {}).map(([name, info]) => ({ name, ...info }));
    if (!rawFrames.length) throw new Error('Atlas không có frame nào.');
    const fw = Array.isArray(spec.canvas) ? Number(spec.canvas[0]) : Number(rawFrames[0].rect[2]);
    const fh = Array.isArray(spec.canvas) ? Number(spec.canvas[1]) : Number(rawFrames[0].rect[3]);
    const avgMs = rawFrames.reduce((s, f) => s + (Number(f.duration_ms) || 150), 0) / rawFrames.length;
    const fps = Math.max(1, Math.round(1000 / avgMs));
    const pv = Array.isArray(rawFrames[0].pivot) ? rawFrames[0].pivot : [Math.floor(fw / 2), fh];
    const frames = rawFrames.map((fr, idx) => {
      const [rx, ry, rw, rh] = fr.rect;
      const cmds = scanlineRects(rw, rh, (x, y) => {
        const ax = rx + x, ay = ry + y;
        if (ax < 0 || ay < 0 || ax >= png.width || ay >= png.height) return null;
        const o = (ay * png.width + ax) * 4;
        const a = png.data[o + 3];
        return a === 0 ? null : toHex(png.data[o], png.data[o + 1], png.data[o + 2], a);
      });
      return {
        clip: fr.clip || fr.name || `frame_${idx + 1}`,
        duration: Math.max(1, Math.round((Number(fr.duration_ms) || avgMs) / (1000 / fps))),
        layers: [{ name: 'Artwork', visible: true, opacity: 1, commands: cmds }],
      };
    });
    return makeSpriteAgentSpec({
      name: slug(spec.name || path.basename(path.dirname(inputPath)) || baseName),
      width: fw,
      height: fh,
      fps,
      anchor: { x: Number(pv[0]) || Math.floor(fw / 2), y: Number(pv[1]) || fh },
      frames,
    });
  }

  return null;
}

export async function runBuild(args, root) {
  const input=value(args,'--input',args.find(x=>!x.startsWith('--')));
  const outArg=value(args,'--out');
  if (!input) throw new Error('Dùng: node sprite-ai.mjs build <asset.json|source.json|atlas.json> [--out <Godot asset dir>] [--scale N]');
  const inputPath=path.resolve(input), scale=value(args,'--scale','1');
  if (!fs.existsSync(inputPath)) throw new Error(`Không thấy input: ${inputPath}`);
  const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'sprite-ai-build-'));
  try {
    const rawInput=fs.readFileSync(inputPath,'utf8').replace(/^\uFEFF/,'');
    const inputSpec=JSON.parse(rawInput);
    const baseName=slug(inputSpec.name||path.basename(inputPath).replace(/\.json$/i,''));
    let projectPath=inputPath;
    if (inputSpec.format !== 'sprite-agent') {
      const converted = convertPixelArtStudioInput(inputSpec, inputPath, baseName);
      if (!converted) throw new Error('Input phải là JSON format "sprite-agent" hoặc source.json / atlas.json legacy pixel-art-studio.');
      projectPath = path.join(tmp, `${baseName}.json`);
      fs.writeFileSync(projectPath, JSON.stringify(converted), 'utf8');
    }
    const project=JSON.parse(fs.readFileSync(projectPath,'utf8').replace(/^\uFEFF/,''));
    const name=slug(project.name||baseName);
    const outDir=path.resolve(outArg || name);
    const frameDir=path.join(tmp,'frames');
    const cliArgs=[projectPath,'--export-pack',outDir,'--godot-only','--tscn','--dedupe','--pad','1','--export-frames',frameDir,'--scale',scale,'--json'];
    const checkOutput=run(path.join(root,'sprite-check.mjs'),cliArgs);
    let checkSummary={ok:true};
    const jsonLine=checkOutput.trim().split('\n').reverse().find(l=>l.startsWith('{'));
    if(jsonLine){try{const parsed=JSON.parse(jsonLine);checkSummary={ok:parsed.ok,errorCount:parsed.errorCount,warningCount:parsed.warningCount,...(parsed.warnings?.length?{warnings:parsed.warnings.slice(0,8)}:{})};}catch{}}
    const meta=Array.isArray(project.frames)&&project.frames.length?project.frames:[{clip:project.clip||'idle',direction:project.direction||''}];
    const groups=new Map();
    meta.forEach((f,i)=>{
      const clip=slug(baseClip(f)); const dir=directionOf(f); const key=`${clip}${dir?'_'+dir.toLowerCase():''}`;
      if(!groups.has(key))groups.set(key,[]);
      groups.get(key).push({index:i,frame:f});
    });
    const previews=[],motion=[];
    const sc=Number(scale)||1, anchorY=project.anchor&&Number.isFinite(Number(project.anchor.y))?Number(project.anchor.y)*sc:null;
    for (const [key,entries] of groups) {
      if (entries.length < 2) continue;
      const decoded=entries.map(({index})=>decodePNG(fs.readFileSync(path.join(frameDir,`${name}_frame_${index+1}.png`))));
      if (decoded.some(d=>d.width!==decoded[0].width||d.height!==decoded[0].height)) throw new Error(`Frame size không khớp trong clip ${key}`);
      const fps=Number(project.clipFps?.[key]??project.clipFps?.[key.replace(/_[a-z]+$/,'')]??entries[0].frame.fps??project.fps)||8;
      const delays=entries.map(e=>Math.max(20,1000/fps*(Number(e.frame.duration??e.frame.dur)||1)));
      const gifPath=path.join(outDir,`${name}_${key}.gif`);
      fs.writeFileSync(gifPath,encodeGif(decoded.map(d=>d.data),decoded[0].width,decoded[0].height,delays));
      previews.push(path.basename(gifPath));
      for (const it of motionLint(decoded.map(d=>d.data),decoded[0].width,decoded[0].height,{clip:key,anchorY,loop:project.loop!==false}).issues) motion.push(fmtMotion(it));
    }
    const report={ok:checkSummary.ok!==false,out:outDir,gif:previews,files:fs.readdirSync(outDir).filter(f=>!previews.includes(f)).sort(),checker:checkSummary,motionCount:motion.length,motion:motion.slice(0,12)};
    console.log(JSON.stringify(report));
    return report;
  } finally { fs.rmSync(tmp,{recursive:true,force:true}); }
}
