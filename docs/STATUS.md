# Laporan Akhir: Posyandu Digital

Semua tahap selesai (11 Desember 2026). Aplikasi Android untuk kader posyandu: data balita & orang tua, penimbangan bulanan (N/T/B, grafik, Perlu Rujukan), dan jadwal/pengingat imunisasi. Offline (sqflite), tanpa akun.

Dashboard: http://localhost:4000 (pm2 `builder-posyandu-digital`)

## Lingkungan (Windows 11, tanpa Mac)
- Flutter 3.47.7 (`C:\src\flutter`), Dart 3.13.5, Java 21, Node 24, pm2 7.1.4, git, Chrome.
- Android SDK `%LOCALAPPDATA%\Android\Sdk`. Saat build pertama Gradle memasang otomatis NDK 28.2, Platform 35, CMake 3.22.1 (dengan izin user).
- Emulator: AVD `Pixel_8` (Android 37, x86_64), serial `emulator-5554` (pm2 `emulator-android`, sudah dihentikan; jalankan lagi bila perlu tes). Zona waktu emulator diset `Asia/Makassar` agar sama dengan laptop.
- Maestro 2.13.0: `%USERPROFILE%\.maestro\bin\maestro.bat` (tidak di PATH).
- Live view: `tools/liveview.mjs` (adb screencap), pm2 sudah dihentikan setelah tahap fix.
- `app/android/gradle.properties`: `kotlin.incremental=false` (project di D:, pub cache di C: membuat cache Kotlin gagal).

## Tahap
| Tahap | Status |
|---|---|
| 0 Setup | selesai |
| 1 Intake | selesai |
| 2 PRD & Desain (15 layar) | selesai, disetujui (Gerbang 1) |
| 3 Build | selesai, disetujui (Gerbang 2) |
| 4 Promo | selesai |
| 5 E2E | selesai: 4/4 flow lulus di Android |
| 6 Fix | dilewati (tidak ada tes gagal) |

## Hasil build
- `flutter analyze`: bersih. `flutter test`: 46 test lulus (aturan bisnis 1–14, cadangan 15–18, tampilan huruf 1× & 2×).
- `dist/posyandu-digital-1.0.0-release.apk` (54 MB, ditandatangani debug key, untuk sideload) dan `dist/posyandu-digital-1.0.0-debug.apk`.
- Tur Maestro `.maestro/tour.yaml`: 15 layar → `.builder/artifacts/build/android/<id>.png` (tab Desain vs Hasil). Tur kini menunggu `kartu-rujukan` sebelum memotret Beranda (sebelumnya tertangkap layar loading).
## Hasil tes E2E (Android, emulator-5554)
| Flow | Hasil |
|---|---|
| tambah-balita | lulus |
| timbang-naik | lulus |
| rujukan-tt | lulus |
| catat-imunisasi | lulus |

Jalankan ulang: `bash tools/run-e2e.sh` (log di `.builder/logs/test-android-<flow>.log`). iOS: kode siap, belum diuji (tidak ada Mac), lihat docs/IOS_SETUP.md.

## Bahan promosi (`promo/`)
- `copy.md`: tagline, deskripsi, 3 manfaat, CTA, caption.
- `out/flyer-a5.pdf` (1 halaman A5), `out/brosur-trifold.pdf` (2 halaman A4 lanskap, luar dan dalam), `out/post-1080.png` (1080×1080).
- Sumber HTML: `flyer-a5.html`, `brosur-trifold.html`, `post-1080.html`, gaya bersama `promo.css`, screenshot asli di `img/`.

## Cara memasang APK
- Lewat kabel: `adb install -r dist/posyandu-digital-1.0.0-release.apk`.
- Tanpa kabel: kirim file APK ke HP Android (WhatsApp/Drive), buka, izinkan "pasang dari sumber ini", lalu Pasang.
- APK ditandatangani debug key: cocok untuk uji coba, bukan untuk Play Store.

## Issue tersisa
Tidak ada.

## Catatan / penyimpangan dari desain
- Halaman Detail, Form, Perlu Rujukan, Jadwal, Kelola Data terbuka tanpa navigasi bawah (halaman tumpuk dengan tombol kembali).
- Daftar Balita diurutkan: Perlu Rujukan dulu, lalu Imunisasi Terlambat, lalu abjad.
- Bug ditemukan E2E dan diperbaiki: `resource-id` basi saat baris daftar berubah urutan → `TestId` memakai `KeyedSubtree`.

## Dokumen
README.md, docs/PRD.md, docs/IOS_SETUP.md, docs/LOOM_SCRIPT.md, promo/copy.md.

## Git
Branch `main`, remote `origin` = https://github.com/Me-Sayz/posyandu-digital (publik).
