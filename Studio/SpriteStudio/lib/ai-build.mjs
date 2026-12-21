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

export async function runBuild(args, root) {
  const input=value(args,'--input',args.find(x=>!x.startsWith('--')));
  const outArg=value(args,'--out');
  if (!input) throw new Error('Dùng: node sprite-ai.mjs build <asset.json|asset.ascii.json> [--out <Godot asset dir>] [--scale N]');
  const inputPath=path.resolve(input), scale=value(args,'--scale','1');
  if (!fs.existsSync(inputPath)) throw new Error(`Không thấy input: ${inputPath}`);
  const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'sprite-ai-build-'));
  try {
    const rawInput=fs.readFileSync(inputPath,'utf8').replace(/^\uFEFF/,'');
    const inputSpec=JSON.parse(rawInput);
    const hasGrid=Array.isArray(inputSpec.grid)
      ||(Array.isArray(inputSpec.layers)&&inputSpec.layers.some(l=>Array.isArray(l?.grid)))
      ||(Array.isArray(inputSpec.frames)&&inputSpec.frames.some(f=>Array.isArray(f?.grid)||(Array.isArray(f?.layers)&&f.layers.some(l=>Array.isArray(l?.grid)))));
    const isAscii=/\.ascii\.json$/i.test(inputPath)||(inputSpec.format!=='sprite-agent'&&hasGrid);
    const baseName=slug(inputSpec.name||path.basename(inputPath).replace(/(?:\.ascii)?\.json$/i,''));
    let projectPath=inputPath;
    if (isAscii) {
      projectPath=path.join(tmp,`${baseName}.json`);
      run(path.join(root,'ascii2sprite.mjs'),[inputPath,'--out',projectPath,'--json']);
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
