#!/usr/bin/env node
// build.mjs — Gộp Sprite-Studio-3_0.html + web/*.css + web/*.js + lib/renderer.js thành MỘT file HTML
// duy nhất, mở offline trực tiếp trên điện thoại (không cần thư mục web/ lib/ đi kèm).
// 0 dependency, chỉ cần Node. Chạy trong thư mục chứa file này:
//
//   node build.mjs               -> xuất dist/Sprite-Studio-3_0-full.html
//   node build.mjs --check       -> chỉ báo file full còn mới hay cũ so với nguồn (exit 1 nếu cũ/thiếu)
//   node build.mjs --out <file>  -> đổi nơi xuất (đường dẫn tính từ thư mục chứa build.mjs)
//   node build.mjs --src <html>  -> đổi file HTML nguồn (mặc định Sprite-Studio-3_0.html)
//   node build.mjs --no-verify   -> bỏ bước kiểm tra parity sau khi build
//
// Cách hoạt động: giữ nguyên thứ tự trong HTML nguồn; mỗi <link rel="stylesheet" href="..."> thành <style>,
// mỗi <script src="..."></script> thành <script> riêng (giữ nguyên ngữ nghĩa nạp từng script như bản tách).
// Sau khi gộp: tự kiểm cú pháp từng script, kiểm không còn link file cục bộ, rồi chạy --verify-parity.
// File trong dist/ là TỰ SINH — KHÔNG sửa tay, hãy sửa nguồn rồi build lại.

import fs from 'fs';
import path from 'path';
import vm from 'vm';
import crypto from 'crypto';
import { fileURLToPath } from 'url';
import { execFileSync } from 'child_process';

const here = path.dirname(fileURLToPath(import.meta.url));
const argv = process.argv.slice(2);
const has = f => argv.includes(f);
const arg = f => { const i = argv.indexOf(f); return i >= 0 && argv[i + 1] && !argv[i + 1].startsWith('--') ? argv[i + 1] : null; };
const fail = m => { console.error('LỖI  ' + m); process.exit(1); };
const warn = m => console.warn('CẢNH BÁO ' + m);
const kb = n => (n / 1024).toFixed(1) + ' KB';

const srcName = arg('--src') || 'Sprite-Studio-3_0.html';
const srcPath = path.resolve(here, srcName);
if (!fs.existsSync(srcPath)) fail('Không thấy file HTML nguồn: ' + srcPath);
const srcDir = path.dirname(srcPath);
const outPath = path.resolve(here, arg('--out') || path.join('dist', path.basename(srcName, '.html') + '-full.html'));
if (outPath === srcPath) fail('--out trùng file nguồn, sẽ ghi đè nguồn. Chọn đường dẫn khác.');

// Đường dẫn "cục bộ" = không có scheme (http:, data:, javascript:...), không phải //host hay #anchor.
const isLocal = u => !!u && !/^(?:[a-z][a-z0-9+.-]*:|\/\/|#)/i.test(u);
const attrOf = (tag, name) => {
  const m = tag.match(new RegExp('\\b' + name + '\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\')', 'i'));
  return m ? { value: m[1] ?? m[2], raw: m[0] } : null;
};

let html = fs.readFileSync(srcPath, 'utf8').replace(/^\uFEFF/, '');
const hash = crypto.createHash('sha256').update(html);
const used = [];

const readLocal = (u, label) => {
  const clean = u.split(/[?#]/)[0];
  const p = path.resolve(srcDir, clean);
  if (!fs.existsSync(p)) fail(`${label} trỏ tới file không tồn tại: ${u} (tìm ở ${p})`);
  const txt = fs.readFileSync(p, 'utf8').replace(/^\uFEFF/, '');
  hash.update('\0' + clean + '\0' + txt);
  used.push({ file: clean, bytes: Buffer.byteLength(txt) });
  return { txt, name: clean };
};

// Cảnh báo sớm: thẻ khác (img, icon, audio...) trỏ tới file cục bộ mà build này KHÔNG gộp.
for (const m of html.matchAll(/<(link|img|source|audio|video|iframe|embed|object)\b[^>]*>/gi)) {
  const tag = m[0];
  if (m[1].toLowerCase() === 'link' && /\brel\s*=\s*["']?stylesheet/i.test(tag)) continue;
  const u = (attrOf(tag, 'src') || attrOf(tag, 'href') || attrOf(tag, 'data') || {}).value;
  if (isLocal(u)) warn(`Thẻ ${tag.slice(0, 70)} trỏ file cục bộ nhưng build không gộp loại này — bản full sẽ hỏng link đó.`);
}

// 1) CSS: <link rel="stylesheet" href="local.css"> -> <style>
html = html.replace(/<link\b[^>]*>/gi, tag => {
  if (!/\brel\s*=\s*["']?stylesheet/i.test(tag)) return tag;
  const h = attrOf(tag, 'href');
  if (!h || !isLocal(h.value)) return tag;
  const { txt, name } = readLocal(h.value, '<link stylesheet>');
  return `<style>\n/* ${name} */\n${txt.replace(/<\/style/gi, '<\\/style')}\n</style>`;
});

// 2) JS: <script src="local.js"></script> -> <script>...</script> (mỗi file một thẻ riêng, giữ thứ tự)
html = html.replace(/<script\b([^>]*)>\s*<\/script>/gi, (tag, attrs) => {
  const s = attrOf(attrs, 'src');
  if (!s || !isLocal(s.value)) return tag;
  const { txt, name } = readLocal(s.value, '<script src>');
  const isModule = /\btype\s*=\s*["']?module/i.test(attrs);
  if (isModule) {
    if (/^\s*(?:import|export)\b/m.test(txt)) warn(`${name} là ES module có import/export — inline trong 1 file có thể hỏng.`);
  } else {
    try { new vm.Script(txt, { filename: name }); } // chỉ biên dịch để bắt lỗi cú pháp, KHÔNG chạy
    catch (e) {
      const line = (String(e.stack || '').match(new RegExp(name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ':(\\d+)')) || [])[1];
      fail(`Lỗi cú pháp trong ${name}${line ? ' dòng ' + line : ''}: ${e.name}: ${e.message}`);
    }
  }
  const rest = attrs.replace(s.raw, '').replace(/\s+/g, ' ').trim();
  const safe = txt.replace(/<\/script/gi, '<\\/script').replace(/<!--/g, '<\\!--');
  return `<script${rest ? ' ' + rest : ''}>\n/* ${name} */\n${safe}\n</script>`;
});

// 3) Dấu nhận biết bản build (xác định, không có ngày giờ để --check so sánh được)
const sha = hash.digest('hex').slice(0, 8);
const stamp = `<!-- Tự sinh bởi build.mjs từ ${path.basename(srcName)} + ${used.length} file | nguồn sha256:${sha} | KHÔNG sửa tay, hãy sửa nguồn rồi chạy: node build.mjs -->`;
html = /<!doctype[^>]*>/i.test(html) ? html.replace(/<!doctype[^>]*>/i, d => d + '\n' + stamp) : stamp + '\n' + html;

// 4) Kiểm bản gộp
if (!html.includes('/*RS*/') || !html.includes('/*RE*/')) fail('Bản gộp thiếu mốc /*RS*/ … /*RE*/ của lib/renderer.js (CLI cần mốc này).');
const leftover = [];
const skeleton = html.replace(/<(script|style)\b[^>]*>[\s\S]*?<\/\1>/gi, ''); // bỏ phần code đã nhúng để không bắt nhầm chuỗi trong JS
for (const m of skeleton.matchAll(/<(?:script|link)\b[^>]*>/gi)) {
  const u = (attrOf(m[0], 'src') || attrOf(m[0], 'href') || {}).value;
  if (isLocal(u)) leftover.push(u);
}
if (leftover.length) fail('Bản full vẫn còn link file cục bộ: ' + leftover.join(', '));

// --check: chỉ so sánh, không ghi
if (has('--check')) {
  const cur = fs.existsSync(outPath) ? fs.readFileSync(outPath, 'utf8') : null;
  if (cur === html) { console.log(`OK  ${path.relative(here, outPath)} đang MỚI (sha ${sha}).`); process.exit(0); }
  console.log(`CŨ  ${path.relative(here, outPath)} ${cur === null ? 'chưa tồn tại' : 'khác nguồn hiện tại'} — chạy: node build.mjs`);
  process.exit(1);
}

fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, html);
console.log(`BUILD  ${path.basename(srcName)} + ${used.length} file -> ${path.relative(here, outPath)} (${kb(Buffer.byteLength(html))}, sha ${sha})`);
for (const u of used) console.log(`  • ${u.file}  ${kb(u.bytes)}`);

// 5) Kiểm parity trên chính file full vừa tạo (chứng minh các hàm dùng chung đã nằm trong file)
if (!has('--no-verify')) {
  const cli = path.join(here, 'sprite-check.mjs');
  if (!fs.existsSync(cli)) warn('Không thấy sprite-check.mjs, bỏ qua bước kiểm parity.');
  else {
    try {
      const out = execFileSync(process.execPath, [cli, '--verify-parity', '--html', outPath], { encoding: 'utf8', stdio: 'pipe' });
      console.log('VERIFY ' + (out.split('\n').find(l => l.startsWith('PARITY')) || 'parity OK').trim());
    } catch (e) {
      console.error(String(e.stdout || e.message));
      fail('Kiểm parity trên file full thất bại — xem log ở trên.');
    }
  }
}
console.log('XONG  Mở file full trong dist/ trên điện thoại (không cần thư mục web/ lib/).');
