#!/usr/bin/env node
// Dashboard builder (Node murni, tanpa npm install).
// Jalankan: pm2 start dashboard/server.mjs --name builder-posyandu-digital -- --project <root>
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const argi = process.argv.indexOf('--project');
const ROOT = path.resolve(argi > 0 ? process.argv[argi + 1] : path.join(here, '..'));
const PORT = Number(process.env.PORT || 4000);
const ALLOWED = ['.builder/artifacts', '.builder/logs', 'design', 'promo', 'docs'];
const TYPES = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.png': 'image/png',
  '.jpg': 'image/jpeg', '.pdf': 'application/pdf', '.md': 'text/markdown; charset=utf-8',
  '.log': 'text/plain; charset=utf-8', '.txt': 'text/plain; charset=utf-8', '.json': 'application/json',
  '.svg': 'image/svg+xml', '.js': 'text/javascript', '.yaml': 'text/plain; charset=utf-8',
};

const inside = (p, base) => {
  const rel = path.relative(base, p);
  return rel === '' || (!rel.startsWith('..') && !path.isAbsolute(rel));
};
const allowedPath = (rel) => {
  const abs = path.resolve(ROOT, rel);
  return ALLOWED.some((a) => inside(abs, path.resolve(ROOT, a))) ? abs : null;
};
const tail = (file, n) => {
  try { return fs.readFileSync(file, 'utf8').split(/\r?\n/).filter(Boolean).slice(-n); }
  catch { return []; }
};
const json = (res, obj, code = 200) => {
  res.writeHead(code, { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' });
  res.end(JSON.stringify(obj));
};

const clients = new Set();
let pending = new Set();
let timer = null;
const notify = (area) => {
  pending.add(area);
  clearTimeout(timer);
  timer = setTimeout(() => {
    const data = JSON.stringify([...pending]);
    pending = new Set();
    for (const c of clients) c.write(`event: update\ndata: ${data}\n\n`);
  }, 300);
};
for (const d of ['.builder', 'design', 'promo', 'docs']) {
  const abs = path.join(ROOT, d);
  if (!fs.existsSync(abs)) fs.mkdirSync(abs, { recursive: true });
  try {
    fs.watch(abs, { recursive: true }, (_e, f) => {
      const rel = (d + '/' + String(f || '')).replace(/\\/g, '/');
      if (rel.startsWith('.builder/artifacts/live')) return;
      if (rel.startsWith('.builder/logs')) notify('log');
      else if (rel.startsWith('.builder')) notify('status');
      else notify(d);
    });
  } catch (e) { console.error('watch gagal', d, e.message); }
}
setInterval(() => { for (const c of clients) c.write(': heartbeat\n\n'); }, 15000);

http.createServer((req, res) => {
  const u = new URL(req.url, 'http://x');
  const p = decodeURIComponent(u.pathname);
  if (p === '/') {
    res.writeHead(200, { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store' });
    return res.end(fs.readFileSync(path.join(here, 'index.html')));
  }
  if (p === '/api/status') {
    let status = null;
    try { status = JSON.parse(fs.readFileSync(path.join(ROOT, '.builder/status.json'), 'utf8')); } catch {}
    const events = tail(path.join(ROOT, '.builder/events.jsonl'), 300).map((l) => {
      try { return JSON.parse(l); } catch { return null; }
    }).filter(Boolean);
    let logs = [];
    try { logs = fs.readdirSync(path.join(ROOT, '.builder/logs')).map((f) => '.builder/logs/' + f); } catch {}
    return json(res, { status, events, logs });
  }
  if (p === '/api/log') {
    const rel = u.searchParams.get('path') || '';
    const abs = path.resolve(ROOT, rel);
    if (!inside(abs, path.resolve(ROOT, '.builder/logs'))) return json(res, { error: 'ditolak' }, 403);
    return json(res, { path: rel, lines: tail(abs, Number(u.searchParams.get('lines') || 300)) });
  }
  if (p === '/api/git') {
    return execFile('git', ['log', '-n', '30', '--date=iso', '--pretty=format:%h|%ad|%s', '--name-status'],
      { cwd: ROOT }, (err, out) => {
        if (err) return json(res, { commits: [] });
        const commits = [];
        for (const line of out.split(/\r?\n/)) {
          const m = line.match(/^([0-9a-f]{7,})\|([^|]+)\|(.*)$/);
          if (m) commits.push({ hash: m[1], date: m[2], subject: m[3], files: [] });
          else if (line.trim() && commits.length) commits[commits.length - 1].files.push(line.trim());
        }
        json(res, { commits });
      });
  }
  if (p === '/events') {
    res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-store', connection: 'keep-alive' });
    res.write('retry: 3000\n\n');
    clients.add(res);
    req.on('close', () => clients.delete(res));
    return;
  }
  if (p.startsWith('/files/')) {
    const abs = allowedPath(p.slice('/files/'.length));
    if (!abs || !fs.existsSync(abs) || fs.statSync(abs).isDirectory()) { res.writeHead(404); return res.end('tidak ada'); }
    res.writeHead(200, { 'content-type': TYPES[path.extname(abs).toLowerCase()] || 'application/octet-stream', 'cache-control': 'no-store' });
    return fs.createReadStream(abs).pipe(res);
  }
  res.writeHead(404); res.end('tidak ada');
}).listen(PORT, () => console.log(`Dashboard: http://localhost:${PORT}  (project ${ROOT})`));
