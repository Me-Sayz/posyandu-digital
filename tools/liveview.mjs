#!/usr/bin/env node
// Live view Android (versi Windows): ambil screenshot emulator tiap 3 detik lewat adb screencap.
// Pakai (dari root project): pm2 start tools/liveview.mjs --name liveview-posyandu-digital --cwd <root>
// Ditulis dalam Node (bukan bash) supaya pm2 di Windows tidak salah memilih bash milik WSL.
import { execFile } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const sdk = process.env.ANDROID_HOME || path.join(process.env.LOCALAPPDATA || '', 'Android', 'Sdk');
const adb = path.join(sdk, 'platform-tools', process.platform === 'win32' ? 'adb.exe' : 'adb');
const out = path.resolve('.builder/artifacts/live');
fs.mkdirSync(out, { recursive: true });

function shot() {
  execFile(adb, ['exec-out', 'screencap', '-p'], { encoding: 'buffer', maxBuffer: 64 * 1024 * 1024 },
    (err, stdout) => {
      if (!err && stdout && stdout.length > 1000) {
        const tmp = path.join(out, 'android.tmp.png');
        fs.writeFileSync(tmp, stdout);
        fs.renameSync(tmp, path.join(out, 'android.png'));
      }
      setTimeout(shot, 3000);
    });
}
shot();
