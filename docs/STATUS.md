# Status Pengerjaan: Posyandu Digital

Dashboard: http://localhost:4000 (pm2 `builder-posyandu-digital`)

## Lingkungan (Windows 11, tanpa Mac)
- Flutter 3.47.7 (`C:\src\flutter`), Dart 3.13.5, Java 21, Node 24, pm2 7.1.4, git, Chrome.
- Android SDK `%LOCALAPPDATA%\Android\Sdk`. Saat build pertama Gradle memasang otomatis NDK 28.2, Platform 35, CMake 3.22.1 (dengan izin user).
- Emulator: AVD `Pixel_8` (Android 37, x86_64), serial `emulator-5554`, pm2 `emulator-android`. Zona waktu emulator diset `Asia/Makassar` agar sama dengan laptop.
- Maestro 2.13.0: `%USERPROFILE%\.maestro\bin\maestro.bat` (tidak di PATH).
- Live view: pm2 `liveview-posyandu-digital` (`tools/liveview.mjs`, adb screencap).
- `app/android/gradle.properties`: `kotlin.incremental=false` (project di D:, pub cache di C: membuat cache Kotlin gagal).

## Tahap
| Tahap | Status |
|---|---|
| 0 Setup | selesai |
| 1 Intake | selesai |
| 2 PRD & Desain (15 layar) | selesai, disetujui (Gerbang 1) |
| 3 Build | **menunggu persetujuan (Gerbang 2)** |
| 4 Promo | belum |
| 5 E2E | 4 flow sudah lulus di Android (dijalankan lebih awal); dijalankan ulang di tahap ini |
| 6 Fix | belum |

## Hasil build
- `flutter analyze`: bersih. `flutter test`: 46 test lulus (aturan bisnis 1–14, cadangan 15–18, tampilan huruf 1× & 2×).
- `dist/posyandu-digital-1.0.0-release.apk` (54 MB, ditandatangani debug key, untuk sideload) dan `dist/posyandu-digital-1.0.0-debug.apk`.
- Tur Maestro `.maestro/tour.yaml`: 15 layar → `.builder/artifacts/build/android/<id>.png` (tab Desain vs Hasil).
- E2E Android: tambah-balita, timbang-naik, rujukan-tt, catat-imunisasi: semua lulus.

## Catatan / penyimpangan dari desain
- Halaman Detail, Form, Perlu Rujukan, Jadwal, Kelola Data terbuka tanpa navigasi bawah (halaman tumpuk dengan tombol kembali).
- Daftar Balita diurutkan: Perlu Rujukan dulu, lalu Imunisasi Terlambat, lalu abjad.
- Bug ditemukan E2E dan diperbaiki: `resource-id` basi saat baris daftar berubah urutan → `TestId` memakai `KeyedSubtree`.

## Dokumen
README.md, docs/PRD.md, docs/IOS_SETUP.md, docs/LOOM_SCRIPT.md. Belum: promo/.

## Git
Branch `main`, belum ada remote (tanyakan URL repo sebelum push).
