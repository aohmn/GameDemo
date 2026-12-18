#!/usr/bin/env node
// sprite-check.mjs — kiểm tra JSON sprite-agent bằng CHÍNH bộ vẽ trong Sprite Studio (không cần trình duyệt).
// Dùng:  node sprite-check.mjs file.json [--ascii N] [--html Sprite-Studio-2_3.html]
//   --ascii N : in hình xem trước frame N (bắt đầu từ 1).  Exit code 1 nếu có lỗi -> agent tự sửa rồi chạy lại.
import fs from 'fs'; import path from 'path'; import {fileURLToPath} from 'url';
const a=process.argv.slice(2), arg=k=>{const i=a.indexOf(k);return i<0?null:a[i+1]};
const file=a.find(x=>!x.startsWith('--')&&a[a.indexOf(x)-1]!=='--ascii'&&a[a.indexOf(x)-1]!=='--html');
if(!file){console.log('Dùng: node sprite-check.mjs file.json [--ascii N] [--html Sprite-Studio.html]');process.exit(2)}
const here=path.dirname(fileURLToPath(import.meta.url));
let html=arg('--html');
if(!html){const c=[...fs.readdirSync(here),...fs.readdirSync('.')].filter(f=>/^Sprite-Studio.*\.html$/i.test(f)||f==='index.html').sort().reverse();
  html=c.map(f=>fs.existsSync(path.join(here,f))?path.join(here,f):f).find(f=>fs.readFileSync(f,'utf8').includes('/*RS*/'))}
if(!html){console.log('Không tìm thấy file Sprite-Studio*.html (bản >= 2_3). Dùng --html <đường dẫn>.');process.exit(2)}
const src=fs.readFileSync(html,'utf8'), blk=src.slice(src.indexOf('/*RS*/'),src.indexOf('/*RE*/'));
const {ht,__comp}=new Function(blk+';return{ht,__comp}')();
let txt=fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'').trim().replace(/^```(?:json)?\s*/i,'').replace(/\s*```$/,'');
let J;try{J=JSON.parse(txt)}catch(e){try{J=JSON.parse(txt.replace(/,\s*([}\]])/g,'$1'));console.log('! JSON có dấu phẩy thừa (tool vẫn tự sửa được)')}catch(e2){console.log('LỖI JSON: '+e.message);process.exit(1)}}
let err=0;const bad=m=>{err++;console.log('LỖI  '+m)}, warn=m=>console.log('CẢNH BÁO '+m);
if(J.format!=='sprite-agent')bad('format phải là "sprite-agent"');
const W=J.width,H=J.height;if(!Number.isInteger(W)||!Number.isInteger(H)||W<8||H<8||W>1024||H>1024){bad('width/height phải là số nguyên 8..1024');process.exit(1)}
if(!J.anchor||!Number.isFinite(J.anchor.x)||!Number.isFinite(J.anchor.y))bad('thiếu anchor {x,y}');
if(!Array.isArray(J.frames)||!J.frames.length){bad('thiếu frames[]');process.exit(1)}
const out=[];
J.frames.forEach((fr,fi)=>{const buf=new Uint8ClampedArray(W*H*4);const layers=Array.isArray(fr.layers)?fr.layers:[{name:'(frame)',commands:fr.commands||[]}];
  const dfs=Object.assign({},J.defs,fr.defs);
  layers.forEach((L,li)=>{const wr=[];if(!Array.isArray(L.commands)||!L.commands.length)bad(`Frame ${fi+1}, lớp ${li+1} (${L.name}): commands rỗng`);
    const px=ht(L.commands||[],W,H,dfs,0,wr);wr.forEach(m=>bad(`Frame ${fi+1}, lớp ${li+1} (${L.name}): ${m}`));
    if(L.visible===false)return;const o=L.opacity??1;if(o<1)for(let i=3;i<px.length;i+=4)px[i]*=o;__comp(buf,px,W,H)});
  let n=0,x0=W,x1=-1,y0=H,y1=-1;const cs=new Set();
  for(let i=0;i<buf.length;i+=4)if(buf[i+3]){n++;const p=i/4,x=p%W,y=(p-x)/W;x0=Math.min(x0,x);x1=Math.max(x1,x);y0=Math.min(y0,y);y1=Math.max(y1,y);cs.add(buf[i]<<16|buf[i+1]<<8|buf[i+2])}
  out.push(buf);
  if(!n){bad(`Frame ${fi+1}: trống, không có pixel nào`);return}
  console.log(`Frame ${fi+1} [${fr.clip||''}]: ${n}px (${(100*n/(W*H)).toFixed(1)}% canvas), bbox x${x0}-${x1} y${y0}-${y1}, ${cs.size} màu`);
  if(x0<2||y0<2||x1>W-3||y1>H-3)warn(`Frame ${fi+1}: hình sát mép canvas, nên chừa lề ~4px`);
  if(cs.size>24)warn(`Frame ${fi+1}: ${cs.size} màu — nên gom về ≤12 màu`);
  if(n/(W*H)<.03)warn(`Frame ${fi+1}: hình quá nhỏ so với canvas`)});
const an=arg('--ascii');if(an){const f=out[an-1];if(!f)bad('Không có frame '+an);else{const cols=Math.min(64,W),st=W/cols,rows=Math.round(H/st/2),pal=new Map(),ch='#@%&*+=ox-:~^';
  console.log(`\nXem trước frame ${an} (ký tự khác nhau = màu khác nhau, '.' = trong suốt):`);
  for(let r=0;r<rows;r++){let l='';for(let c=0;c<cols;c++){const x=Math.min(W-1,Math.floor((c+.5)*st)),y=Math.min(H-1,Math.floor((r+.5)*st*2)),i=(y*W+x)*4;if(f[i+3]<40){l+='.';continue}const k=f[i]<<16|f[i+1]<<8|f[i+2];if(!pal.has(k))pal.set(k,ch[pal.size%ch.length]);l+=pal.get(k)}console.log(l)}}}
console.log(err?`\n=> ${err} lỗi. Sửa các lệnh nêu trên rồi chạy lại.`:'\n=> OK, không có lỗi.');process.exit(err?1:0);
