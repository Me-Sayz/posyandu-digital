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
- Dua varian APK (Android 7.0+, ditandatangani debug key, untuk sideload):
  | File di `dist/` | Isi | Nama di HP | Id aplikasi |
  |---|---|---|---|
  | `posyandu-digital-1.0.0-demo.apk` (arm64, ±19 MB) | 6 balita contoh | Posyandu Demo | `id.posyandu.posyandu_digital` |
  | `posyandu-digital-1.0.0-kosong.apk` (arm64, ±19 MB) | kosong, tanpa tombol data contoh | Posyandu Digital | `id.posyandu.posyandu_digital.kosong` |
  | `*-arm32.apk` (±16 MB) | sama, untuk HP lama 32-bit | | |
  Saklar: `--dart-define=DATA_CONTOH=false` (isi awal) dan `--android-project-arg=varian=kosong` (id + nama). Perintah lengkap di README.
  Ukuran turun dari 54 MB (APK universal) karena per ABI dan tanpa x86_64 (khusus emulator).
- Tur Maestro `.maestro/tour.yaml`: 15 layar → `.builder/artifacts/build/android/<id>.png` (tab Desain vs Hasil). Tur kini menunggu `kartu-rujukan` sebelum memotret Beranda (sebelumnya tertangkap layar loading).
## Hasil tes E2E (Android, emulator-5554)
| Flow | Hasil |
|---|---|
| tambah-balita | lulus |
| timbang-naik | lulus |
| rujukan-tt | lulus |
| catat-imunisasi | lulus |
| profil-orang-tua | lulus |
| pengingat-imunisasi | lulus |
| kosong (versi kosong) | lulus |

Jalankan ulang: `bash tools/run-e2e.sh` (log di `.builder/logs/test-android-<flow>.log`). iOS: kode siap, belum diuji (tidak ada Mac), lihat docs/IOS_SETUP.md.

## Bahan promosi (`promo/`)
- `copy.md`: tagline, deskripsi, 3 manfaat, CTA, caption.
- `out/flyer-a5.pdf` (1 halaman A5), `out/brosur-trifold.pdf` (2 halaman A4 lanskap, luar dan dalam), `out/post-1080.png` (1080×1080).
- Sumber HTML: `flyer-a5.html`, `brosur-trifold.html`, `post-1080.html`, gaya bersama `promo.css`, screenshot asli di `img/`.

## Cara memasang APK
- Rilis publik: https://github.com/Me-Sayz/posyandu-digital/releases/tag/v1.0.0 (hanya versi kosong: `posyandu-digital-1.0.0.apk` arm64 dan `-arm32.apk`). Versi Demo hanya ada di `dist/` lokal.
- Lewat kabel: `adb install -r dist/posyandu-digital-1.0.0-demo.apk` (atau `-kosong.apk`).
- Tanpa kabel: kirim file APK ke HP Android (WhatsApp: lampiran Dokumen, atau Drive), buka, izinkan "pasang dari sumber ini", lalu Pasang.
- APK ditandatangani debug key: cocok untuk uji coba, bukan untuk Play Store.

## Issue tersisa
Tidak ada.

## Catatan / penyimpangan dari desain
- Halaman Detail, Form, Perlu Rujukan, Jadwal, Kelola Data terbuka tanpa navigasi bawah (halaman tumpuk dengan tombol kembali).
- Daftar Balita diurutkan: Perlu Rujukan dulu, lalu Imunisasi Terlambat, lalu abjad.
- Bug ditemukan E2E dan diperbaiki: `resource-id` basi saat baris daftar berubah urutan → `TestId` memakai `KeyedSubtree`.

## Logo aplikasi
- Perisai putih + tanda plus + garis berat badan naik, di latar hijau tosca (`#0F766E`).
- Sumber: `design/logo/logo.svg` (ikon penuh) dan `design/logo/logo-foreground.svg` (lapisan depan ikon adaptif Android), dirender ke PNG 1024.
- Dipasang dengan `flutter_launcher_icons` (konfigurasi di `app/pubspec.yaml`): ikon Android biasa + adaptif (Android 8+) dan semua ukuran ikon iOS. Buat ulang: `C:\src\flutter\bin\dart run flutter_launcher_icons` dari folder `app/` (pakai dart bawaan Flutter; `dart` di PATH versinya lebih lama).

## Revisi 11 Desember 2026 (permintaan user)
- **Profil Orang Tua** (layar baru, `/orang-tua/:id`): ketuk orang tua membuka profil (bukan langsung form ubah). Isi: identitas, daftar anak (ketuk → Detail Balita), tombol "Tambah anak" (orang tua sudah terpilih) dan "Ubah data orang tua". Daftar Orang Tua kini menulis nama anak-anaknya.
- **Pengingat Imunisasi**: selain **Terlambat**, kini ada bagian **Sudah waktunya** (vaksin jatuh tempo, belum lewat 1 bulan dari jadwal).
- Versi kosong: daftar balita kosong menulis "Belum ada data balita", bukan "Tidak ada balita yang cocok".
- Belum ada desain HTML untuk Profil Orang Tua (dibangun langsung mengikuti gaya Detail Balita).

## Dokumen
README.md, docs/PRD.md, docs/IOS_SETUP.md, docs/LOOM_SCRIPT.md, promo/copy.md.

## Git
Branch `main`, remote `origin` = https://github.com/Me-Sayz/posyandu-digital (publik).
