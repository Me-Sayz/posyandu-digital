# Posyandu Digital

Aplikasi mobile (Flutter) untuk **kader posyandu**: mencatat data balita dan orang tua, hasil timbang bulanan, dan jadwal imunisasi. Semua data tersimpan **offline di HP** (SQLite), tanpa login.

Tugas kelompok mata kuliah **Pemrograman Mobile**, **Kelompok 3 (Kesehatan)**:

| Nama | Bagian di demo |
|---|---|
| Surya Adi Prayoga | Modul 1: Data balita & orang tua |
| Gusti Ngurah Fajar Aditya Darma Putra | Modul 2: Penimbangan bulanan |
| Moch. Gilang Romadhon | Modul 3: Imunisasi + Kelola Data |

📦 **Unduh APK:** [Release v1.0.0](https://github.com/Me-Sayz/posyandu-digital/releases/tag/v1.0.0) (Android 7.0+, mulai dengan data kosong)

🎥 **Video demo (Loom):** _<tempel link Loom di sini>_

<p>
<img src="docs/screenshots/beranda.png" width="200" alt="Beranda">
<img src="docs/screenshots/form-timbang.png" width="200" alt="Input penimbangan">
<img src="docs/screenshots/detail-penimbangan.png" width="200" alt="Grafik berat badan">
<img src="docs/screenshots/pengingat-imunisasi.png" width="200" alt="Pengingat imunisasi">
</p>

## Daftar isi
- [Fitur per modul](#fitur-per-modul)
- [Aturan bisnis](#aturan-bisnis)
- [Asumsi](#asumsi)
- [Prinsip desain untuk kader lansia](#prinsip-desain-untuk-kader-lansia)
- [Penyimpanan lokal & cadangan](#penyimpanan-lokal--cadangan)
- [Status platform](#status-platform)
- [Cara menjalankan](#cara-menjalankan)
- [Pengujian](#pengujian)
- [Screenshot](#screenshot)
- [Struktur folder](#struktur-folder)

## Fitur per modul

**Beranda**: tanggal hari ini, kartu besar *Perlu rujukan* (merah), *Imunisasi terlambat* (oranye), *Ditimbang bulan ini X dari Y* (abu-abu), tombol *Mulai penimbangan*, dan ikon ⚙ ke Kelola Data.

### Modul 1: Data balita dan orang tua
- Daftar balita dengan pencarian nama dan filter **Semua / Perlu Rujukan / Imunisasi Terlambat**.
- Tab **Orang Tua**: nama ibu/ayah, alamat, jumlah anak.
- Form tambah/ubah balita: pilih orang tua (atau *Tambah orang tua baru*), nama, **jenis kelamin dengan dua tombol besar**, tanggal lahir lewat kalender (tidak boleh masa depan).
- Form orang tua dengan keyboard telepon untuk no HP.
- **Detail Balita** (halaman pusat): identitas, usia, badge peringatan, tab Profil / Penimbangan / Imunisasi.
- Hapus orang tua/balita **cascade** (ikut menghapus anak, timbangan, imunisasi) dengan dialog konfirmasi yang menyebut apa saja yang ikut terhapus.

### Modul 2: Penimbangan bulanan
- Menu **Timbang**: semua balita dengan tanda **Sudah/Belum** ditimbang bulan ini.
- Form timbang: berat dalam **kg dengan koma** ("8,3") seperti di dacin, huruf besar, keyboard angka.
- **Pratinjau status langsung** saat mengetik, misalnya *"Bulan lalu 9,8 kg, naik 300 gram · Naik (N)"*.
- Peringatan **Perlu Rujukan** muncul sebelum disimpan jika hasilnya T dan sebelumnya T.
- Validasi: berat > 0, jika > 30 kg ditanya *"Maksudnya 8,3 kg?"*, satu kali per bulan, tanggal tidak sebelum lahir/tidak di masa depan.
- **Grafik garis berat badan** (fl_chart), titik hijau = N, merah = T, abu-abu = B.
- Riwayat: tanggal, berat, selisih gram, status kata + kode, tanda rujukan. Riwayat bisa dihapus (dengan konfirmasi), dan status dihitung ulang.
- Daftar **Perlu Rujukan** beserta dua timbangan terakhir.

### Modul 3: Jadwal imunisasi dan pengingat
- Tab Imunisasi di detail balita: setiap vaksin punya usia jadwal dan chip **Sudah + tanggal / Belum waktunya / Jatuh tempo / Terlambat X bln**, serta tombol **Catat**.
- Dialog catat imunisasi: tanggal default hari ini, tidak sebelum lahir, tidak di masa depan.
- Menu **Imunisasi**: pengingat vaksin terlambat dikelompokkan per balita (*"DPT-HB-Hib 1, terlambat 4 bulan"*). Ketuk untuk langsung membuka tab Imunisasi balita itu.
- Halaman **Jadwal Imunisasi** (master vaksin).

### Kelola Data
Cadangan manual, pulihkan, cadangan otomatis, dan muat ulang data contoh. Lihat [Penyimpanan lokal & cadangan](#penyimpanan-lokal--cadangan).

## Aturan bisnis
Dari dosen (aturan tugas, **bukan standar medis**):
- **N (Naik)**: berat bulan ini naik minimal **200 gram** dari bulan lalu. Selain itu **T (Tidak Naik)**.
- **B (Baru)**: penimbangan pertama.
- **Perlu Rujukan**: dua kali T berturut-turut.
- **Usia** dihitung dalam bulan dari tanggal lahir. **Imunisasi terlambat** jika usia sudah lewat 1 bulan dari jadwal dan imunisasi belum dicatat.

Contoh uji dosen (lulus di `flutter test`): 8.000 → 8.300 g = **N**; 8.000 → 8.100 g = **T**; T lalu T = **Perlu Rujukan**.

Kode aturan bisnis ada di `app/lib/logic/` sebagai **fungsi murni**:

| File | Fungsi |
|---|---|
| `status_timbang.dart` | `hitungStatus`, `cekRujukan`, `hitungRiwayat`, konstanta `kenaikanMinimalGram = 200` |
| `usia.dart` | `hitungUsiaBulan`, `kunciBulan` |
| `imunisasi_rules.dart` | `statusImunisasi`, konstanta `batasTerlambatBulan = 1` |
| `berat.dart` | `kgKeGram("8,3") = 8300`, `gramKeKg`, saran berat |

## Asumsi
Interpretasi kelompok kami terhadap aturan dosen:
1. Kenaikan **tepat 200 gram = N** (memakai `>=`). Berat tetap atau turun = T.
2. **"Bulan lalu"** = penimbangan **terakhir** yang tercatat sebelumnya. Jika balita bolos satu bulan, pembandingnya tetap timbangan terakhir yang ada. **"Berturut-turut"** = dua catatan penimbangan yang berurutan.
3. **Perlu Rujukan** = status sekarang T **dan** status penimbangan sebelumnya T. B lalu T **bukan** rujukan. T, N, T **bukan** rujukan. T, T, T tetap rujukan di T ke-2 dan ke-3.
4. Status B/N/T dan Perlu Rujukan **dihitung dinamis dari riwayat** (tidak disimpan di database), supaya tetap benar jika data lama diubah atau dihapus.
5. **Usia** = bulan penuh: `(tahunIni − tahunLahir) × 12 + (bulanIni − bulanLahir)`, dikurangi 1 jika tanggal hari ini < tanggal lahir. Contoh: lahir 15 Maret 2026 → 8 bulan pada 14 Des 2026, 9 bulan pada 15 Des 2026.
6. **Terlambat imunisasi** = `usia >= usia_jadwal + 1` **dan** vaksin belum dicatat. Batas "1 bulan" adalah konstanta `batasTerlambatBulan`.
7. Status imunisasi per vaksin ada 4: **Sudah** (sudah dicatat), **Belum waktunya** (usia < jadwal), **Jatuh tempo** (jadwal ≤ usia < jadwal + 1), **Terlambat** (usia ≥ jadwal + 1). Angka "Terlambat X bln" = usia − jadwal.
8. Berat disimpan sebagai **gram (int)**. Di layar, kader mengetik **kg dengan koma desimal** ("8,3"). Aplikasi mengonversinya ke gram.
9. **Maksimal satu penimbangan per balita per bulan kalender** (dijaga oleh `UNIQUE(balita_id, bulan_kunci)` di database dan validasi di form).
10. Semua fungsi aturan bisnis menerima tanggal **"hari ini" sebagai parameter** (tidak memanggil `DateTime.now()`), supaya bisa diuji.
11. Badge/filter "Imunisasi Terlambat" = balita yang punya minimal satu vaksin berstatus Terlambat.
12. Pulihkan data = **GANTI** semua data (bukan gabung).
13. Master vaksin adalah **data contoh sederhana untuk tugas**: HB-0 (0 bln), BCG (1), Polio 1 (1), DPT-HB-Hib 1 (2), Polio 2 (2), DPT-HB-Hib 2 (3), Polio 3 (3), DPT-HB-Hib 3 (4), Polio 4 (4), IPV (4), Campak/MR (9).

## Prinsip desain untuk kader lansia
Pengguna utamanya ibu-ibu kader usia 40 sampai 60 tahun:
- **Huruf besar**: isi minimal 18sp, judul 24sp ke atas. Diuji otomatis tetap rapi (tanpa overflow) saat **ukuran huruf sistem 2×**.
- **Sentuhan mudah**: area sentuh minimal 56dp, tombol utama 64dp selebar layar, satu tombol utama per layar.
- **Status selalu kata + ikon + warna**, tidak hanya kode atau warna: "Naik (N)", "Tidak Naik (T)", "Timbangan Pertama (B)", "Perlu Rujukan", "Terlambat 2 bln".
- **Warna konsisten**: 🟢 hijau = Naik/Sudah · 🟠 oranye = Tidak Naik/Jatuh tempo · 🔴 merah = Perlu Rujukan/Terlambat (hanya untuk peringatan) · ⚪ abu-abu = Pertama/Belum waktunya. Warna utama hijau tosca `#0F766E`, tema terang dengan kontras tinggi.
- **Minim ketik**: tanggal default hari ini dan dipilih lewat kalender, keyboard angka otomatis, jenis kelamin dengan tombol besar.
- **Tanpa gestur tersembunyi** (tidak ada geser untuk hapus atau tekan lama). Semua hapus/timpa data memakai dialog konfirmasi.
- **Pesan jelas dan tidak cepat hilang** (8 detik + tombol tutup), dengan bahasa sederhana: "Simpan", "Catat", "Kembali".
- Semua gaya diatur sekali di `ThemeData` (`app/lib/theme.dart`) dan widget bersama (`StatusBadge`, `KartuRingkasan`, `TombolBesar`) supaya semua modul seragam.

## Penyimpanan lokal & cadangan
Data tersimpan di **database SQLite di HP ini** (`sqflite`). Tidak ada server, akun, atau internet. **Jika aplikasi dihapus, data ikut hilang.** Karena itu ada menu **Kelola Data** (ikon ⚙ di Beranda):

| | Cadangan manual | Cadangan otomatis |
|---|---|---|
| Dibuat oleh | Kader, tombol **Cadangkan data** | Aplikasi, **sebelum setiap pemulihan** |
| Nama file | `posyandu-cadangan-manual-YYYY-MM-DD-HHmm.json` | `posyandu-cadangan-otomatis-sebelum-pulihkan-YYYY-MM-DD-HHmm.json` |
| Disimpan di | Dibagikan lewat menu bagikan HP (Google Drive, WhatsApp, penyimpanan HP) | Folder dokumen internal aplikasi |
| Jumlah | Bebas | **3 terbaru**, yang lebih lama dihapus otomatis |
| Tujuan | Memindahkan/menyelamatkan data ke luar HP | Jaring pengaman jika salah memulihkan file |

Sebelum mencadangkan, aplikasi menampilkan peringatan bahwa file berisi data pribadi balita dan orang tua.

**Pulihkan data (mode GANTI, bukan gabung):**
1. Pilih file (`file_picker`). File yang bukan cadangan aplikasi ini ditolak dengan pesan jelas.
2. Tampil ringkasan isi file vs data sekarang (jumlah balita, orang tua, penimbangan, imunisasi, tanggal file dibuat) dan peringatan *"Semua data di HP ini akan DIGANTI dengan isi file. Data sekarang akan dicadangkan otomatis dulu."*
3. Aplikasi membuat **cadangan otomatis** data sekarang. **Jika gagal, pemulihan dibatalkan** dan data tidak disentuh.
4. Isi file diimpor dalam **satu transaksi database**. Jika gagal di tengah jalan, semua di-*rollback* dan data lama tetap utuh.
5. Pesan: *"Data berhasil dipulihkan. Data lama disimpan sebagai cadangan otomatis."*

Cadangan otomatis tampil di bagian **Cadangan otomatis** (tanggal, jam, jumlah balita) dengan tombol **Pulihkan** dan **Bagikan**.

Format JSON:
```json
{
  "aplikasi": "posyandu-digital",
  "versi_format": 1,
  "jenis": "manual",
  "dibuat_pada": "2026-12-11T09:30:00.000",
  "data": { "orang_tua": [], "balita": [], "penimbangan": [], "catatan_imunisasi": [] }
}
```
Master `jenis_imunisasi` tidak ikut dicadangkan karena selalu berasal dari seed.

**Muat ulang data contoh**: mengganti semua data dengan 6 balita contoh (untuk demo). Tanggalnya relatif terhadap hari ini, jadi demo selalu valid.

## Status platform
| Platform | Status |
|---|---|
| **Android** | ✅ Dibangun dan diuji: emulator Pixel 8 (Android 37), unit test, widget test, dan E2E Maestro. APK debug & release tersedia. |
| **iOS** | ⚠️ **Siap secara kode tetapi belum diuji**, karena butuh Mac (Xcode), sedangkan kelompok kami memakai Windows. Project dibuat dengan `--platforms ios,android` dan nama tampilan iOS sudah "Posyandu Digital". Langkah menjalankan di Mac: [docs/IOS_SETUP.md](docs/IOS_SETUP.md). |

## Cara menjalankan
Kebutuhan: Flutter stable (3.47+), Android SDK, emulator atau HP Android.
```bash
cd app
flutter pub get
flutter run          # pilih emulator/HP Android
flutter test         # semua unit test & widget test
```
Membangun APK:
```bash
# Versi DEMO (berisi 6 balita contoh, nama app "Posyandu Demo")
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
# Versi KOSONG (untuk dipakai sungguhan, nama app "Posyandu Digital")
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 \
  --android-project-arg=varian=kosong --dart-define=DATA_CONTOH=false
```
Hasil `app-arm64-v8a-release.apk` (±19 MB) untuk HP modern, `app-armeabi-v7a-release.apk` (±16 MB) untuk HP Android lama 32-bit. Keduanya ditandatangani debug key: bisa dipasang langsung, bukan untuk Play Store. Versi Demo dan Kosong punya id aplikasi berbeda, jadi bisa terpasang bersamaan.

Pasang APK ke HP: `adb install -r <file>.apk`, atau kirim file APK ke HP (WhatsApp: lampiran Dokumen) lalu buka (izinkan "instal dari sumber tidak dikenal").

## Pengujian
**Unit test & widget test** (`flutter test`, folder `app/test/`), dengan nama test berbahasa Indonesia:

| No | Test | File |
|---|---|---|
| 1–3 | Contoh dosen: 8.000→8.300 = N, 8.000→8.100 = T, T lalu T = Perlu Rujukan | `aturan_bisnis_test.dart` |
| 4–9 | Pertama = B, naik tepat 200 g = N, turun = T, B→T bukan rujukan, T-N-T bukan rujukan, T-T-T rujukan | `aturan_bisnis_test.dart` |
| 10 | Lahir 15 Mar 2026: 8 bln pada 14 Des, 9 bln pada 15 Des | `aturan_bisnis_test.dart` |
| 11–13 | Vaksin terlambat, sudah, jatuh tempo, belum waktunya | `aturan_bisnis_test.dart` |
| 14 | "8,3" kg = 8300 gram | `aturan_bisnis_test.dart` |
| 15–18 | Cadangan: ekspor-impor sama, file tidak valid ditolak + data utuh, nama file & field "jenis", pulihkan membuat cadangan otomatis + simpan 3 terbaru | `cadangan_test.dart` |
| + | Data contoh sesuai skenario; 9 layar tanpa overflow di huruf 1× dan 2× | `tampilan_test.dart` |

**E2E Maestro** di emulator Android (`.maestro/flows/`):
| Flow | Alur |
|---|---|
| `tambah-balita` | Tambah orang tua lalu balitanya |
| `timbang-naik` | Timbang Nadia 9,8 → 10,1 kg sampai muncul "Naik (N)" |
| `rujukan-tt` | Kenzo T bulan lalu, lalu T bulan ini → peringatan dan daftar Perlu Rujukan |
| `catat-imunisasi` | Catat BCG Bima yang terlambat, lalu BCG hilang dari Pengingat |

```bash
maestro --device emulator-5554 test .maestro/flows/
```

## Screenshot
Diambil dari emulator Android (Maestro `takeScreenshot`):

| Beranda | Daftar Balita | Detail: Penimbangan | Input Timbang |
|---|---|---|---|
| ![](docs/screenshots/beranda.png) | ![](docs/screenshots/daftar-balita.png) | ![](docs/screenshots/detail-penimbangan.png) | ![](docs/screenshots/form-timbang.png) |
| **Detail: Imunisasi** | **Pengingat Imunisasi** | **Perlu Rujukan** | **Kelola Data** |
| ![](docs/screenshots/detail-imunisasi.png) | ![](docs/screenshots/pengingat-imunisasi.png) | ![](docs/screenshots/perlu-rujukan.png) | ![](docs/screenshots/kelola-data.png) |

## Struktur folder
```
posyandu-digital/
├── app/                         # project Flutter
│   ├── lib/
│   │   ├── main.dart            # titik awal, tema, bahasa Indonesia
│   │   ├── router.dart          # go_router: 4 menu bawah + halaman lain
│   │   ├── providers.dart       # Riverpod: database, repository, data
│   │   ├── theme.dart           # warna & ukuran (ThemeData) ramah lansia
│   │   ├── models/              # OrangTua, Balita, Penimbangan, JenisImunisasi, CatatanImunisasi
│   │   ├── data/                # database_helper, repository, seed, backup, data_posyandu
│   │   ├── logic/               # ATURAN BISNIS (fungsi murni): status_timbang, usia, imunisasi_rules, berat
│   │   ├── screens/
│   │   │   ├── dashboard/       # Beranda
│   │   │   ├── balita/          # Modul 1: daftar, form, detail balita & orang tua
│   │   │   ├── penimbangan/     # Modul 2: timbang bulan ini, form, grafik, perlu rujukan
│   │   │   ├── imunisasi/       # Modul 3: pengingat, jadwal, dialog catat
│   │   │   └── kelola_data/     # cadangan & pulihkan
│   │   └── widgets/             # StatusBadge, KartuRingkasan, TombolBesar, dll.
│   └── test/                    # unit test & widget test
├── .maestro/                    # E2E: flows/*.yaml + tour.yaml
├── design/                      # desain UI (HTML + PNG) & tokens.css
├── docs/                        # PRD, brief, IOS_SETUP, LOOM_SCRIPT, screenshots
├── promo/                       # flyer, brosur, post media sosial
├── tools/ dashboard/            # alat bantu pipeline (status & dashboard lokal)
└── README.md
```
