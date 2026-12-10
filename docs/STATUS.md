# STATUS: Posyandu Digital

Dipakai untuk melanjutkan pekerjaan di chat baru. Sumber kebenaran progres: `.builder/status.json` (lihat dashboard).

## Lingkungan (Windows 11, tanpa Mac)
- Flutter 3.47.7 stable (`C:\src\flutter`), Dart 3.13.5, Java 21 (Temurin)
- Android SDK: `%LOCALAPPDATA%\Android\Sdk` (build-tools 35/36.1/37, platform android-36, lisensi SDK ada; cmdline-tools tidak ada, tidak dibutuhkan)
- Emulator: AVD `Pixel_8` (Android 37, google_apis_playstore, x86_64, WHPX). Serial nanti: `emulator-5554`
- Maestro 2.13.0: `%USERPROFILE%\.maestro\bin\maestro.bat` (belum ada di PATH; script memakai path lengkap)
- pm2 7.1.4, Node 24, Chrome `C:\Program Files\Google\Chrome\Application\chrome.exe`
- iOS: dilewati (tidak ada Mac)

## Proses pm2
- `builder-posyandu-digital`: dashboard http://localhost:4000
- `liveview-posyandu-digital`: (mulai Tahap 3) `tools/liveview.mjs`
- `emulator-android`: (mulai Tahap 3)

## Tahap
| Tahap | Status |
|---|---|
| 0 Setup | selesai |
| 1 Brief | selesai (`docs/brief.md`) |
| 2 PRD & Desain | menunggu persetujuan (Gerbang 1): `docs/PRD.md`, 15 layar di `design/screens/`, PNG di `design/png/` |
| 3 Build | belum |
| 4 Promo | belum |
| 5 E2E | belum |
| 6 Fix | belum |

## Catatan
- Repo git lokal di branch `main`. Remote GitHub belum diset; tanyakan URL sebelum push.
