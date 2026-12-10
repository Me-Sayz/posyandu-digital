# PRD: Posyandu Digital

## Ringkasan
Aplikasi Android (kode juga siap iOS) untuk kader posyandu mencatat data balita dan orang tua, hasil timbang bulanan, dan imunisasi. Semua data tersimpan offline di HP (SQLite). Aplikasi menghitung status timbang (B/N/T), menandai balita **Perlu Rujukan** (dua kali Tidak Naik berturut-turut), dan mengingatkan imunisasi yang terlambat. Data bisa dicadangkan ke file JSON dan dipulihkan.

Stack: Flutter (stable) + Dart, Riverpod (state), go_router (navigasi), sqflite (database), fl_chart (grafik), share_plus, file_picker, path_provider, intl.

## Target pengguna
Kader posyandu, kebanyakan ibu-ibu 40 sampai 60 tahun. Kebutuhan: huruf besar, tombol besar, sedikit mengetik, status yang langsung bisa dibaca (kata, bukan hanya warna/kode), tidak ada gestur tersembunyi.

## User stories
1. Sebagai kader, saya ingin mendaftarkan orang tua dan balitanya supaya punya catatan setiap anak.
2. Sebagai kader, saya ingin mencari balita berdasarkan nama dan memfilter yang Perlu Rujukan atau Imunisasi Terlambat.
3. Sebagai kader, saya ingin memasukkan berat dalam kg seperti angka di dacin ("8,3") dan langsung melihat apakah naik atau tidak sebelum menyimpan.
4. Sebagai kader, saya ingin diperingatkan jika balita dua kali tidak naik berturut-turut supaya bisa dirujuk.
5. Sebagai kader, saya ingin melihat grafik berat badan balita.
6. Sebagai kader, saya ingin tahu di awal hari berapa balita yang belum ditimbang bulan ini.
7. Sebagai kader, saya ingin melihat imunisasi yang terlambat per balita dan mencatatnya setelah diberikan.
8. Sebagai kader, saya ingin mencadangkan data ke Google Drive/WhatsApp dan memulihkannya di HP lain tanpa takut data lama hilang.

## Aturan bisnis
Dari dosen (bukan standar medis):
- **N (Naik)**: berat sekarang naik minimal 200 gram dari penimbangan sebelumnya. Selain itu **T (Tidak Naik)**.
- **B (Baru)**: penimbangan pertama.
- **Perlu Rujukan**: dua kali T berturut-turut.
- **Usia** dalam bulan penuh dari tanggal lahir. **Terlambat imunisasi**: usia sudah lewat 1 bulan dari jadwal dan belum dicatat.

## Asumsi (interpretasi kelompok)
1. Naik tepat 200 gram = N (`>=`). Tetap atau turun = T.
2. "Bulan lalu" = penimbangan terakhir yang tercatat sebelumnya, meskipun bolos satu bulan. "Berturut-turut" = dua catatan penimbangan yang berurutan.
3. Perlu Rujukan = status sekarang T **dan** status sebelumnya T. B→T bukan rujukan; T,N,T bukan rujukan; T,T,T rujukan di catatan ke-2 dan ke-3.
4. Status B/N/T dan Perlu Rujukan dihitung dinamis dari riwayat, tidak disimpan di database.
5. Usia = `(tahunIni − tahunLahir) × 12 + (bulanIni − bulanLahir)`, dikurangi 1 jika tanggal hari ini < tanggal lahir. Lahir 15 Mar 2026: 8 bln pada 14 Des 2026, 9 bln pada 15 Des 2026.
6. Terlambat = `usia >= jadwal + BATAS_TERLAMBAT_BULAN` (konstanta = 1) dan belum dicatat.
7. Status vaksin: **Sudah** (dicatat), **Belum waktunya** (usia < jadwal), **Jatuh tempo** (jadwal ≤ usia < jadwal+1), **Terlambat** (usia ≥ jadwal+1).
8. Berat disimpan sebagai gram (int). Input dalam kg dengan koma ("8,3" → 8300).
9. Maksimal satu penimbangan per balita per bulan kalender.
10. Fungsi aturan bisnis murni di `lib/logic/`, menerima tanggal "hari ini" sebagai parameter.
11. "Imunisasi terlambat" di Beranda dan filter = balita yang punya minimal satu vaksin berstatus Terlambat.
12. Pulihkan data = **GANTI** semua data (bukan gabung). Master `jenis_imunisasi` tidak ikut dicadangkan.

## Daftar layar
| id | Nama | Tujuan | Komponen utama | Navigasi |
|---|---|---|---|---|
| beranda | Beranda | Ringkasan hari ini | Tanggal, 3 KartuRingkasan (rujukan merah, imunisasi terlambat oranye, ditimbang abu), TombolBesar "Mulai penimbangan", ikon Kelola Data | Kartu → Perlu Rujukan / Pengingat / Timbang; ikon → Kelola Data |
| daftar-balita | Daftar Balita | Cari & filter balita | Tab "Balita \| Orang Tua", kolom cari, chip filter (Semua/Perlu Rujukan/Imunisasi Terlambat), item balita + badge, FAB "Tambah balita" | Item → Detail Balita |
| form-balita | Tambah/Edit Balita | Input data anak | Dropdown orang tua + "Tambah orang tua baru", nama, 2 tombol besar L/P, date picker tanggal lahir, tombol Simpan | Simpan → Detail Balita |
| daftar-orangtua | Daftar Orang Tua | Lihat keluarga | Kartu: nama ibu/ayah, alamat, nama anak-anaknya; tombol tambah | Item → Profil Orang Tua |
| profil-orangtua | Profil Orang Tua | Lihat satu keluarga | Identitas (ibu, ayah, alamat, no HP), daftar anak + badge, "Tambah anak" (orang tua sudah terpilih), "Ubah data orang tua" | Anak → Detail Balita; Ubah → Edit Orang Tua |
| form-orangtua | Tambah/Edit Orang Tua | Input orang tua | Nama ibu, nama ayah, alamat, no HP (keyboard telepon), Simpan, Hapus (edit) | Kembali |
| detail-profil | Detail Balita: Profil | Halaman pusat | Header identitas + usia + orang tua + badge; tab Profil/Penimbangan/Imunisasi; Ubah, Hapus | Tab |
| detail-penimbangan | Detail Balita: Penimbangan | Riwayat & grafik | Grafik garis (titik N hijau, T merah, B abu-abu, sesuai permintaan), riwayat (tanggal, kg, selisih, status kata+kode, tanda rujukan), TombolBesar "Timbang" | Timbang → Form Timbang |
| detail-imunisasi | Detail Balita: Imunisasi | Status vaksin | Daftar vaksin: nama, usia jadwal, chip status, tombol "Catat" | Catat → Dialog Catat |
| timbang-bulan-ini | Penimbangan Bulan Ini | Siapa yang belum ditimbang | Ringkasan X dari Y, daftar balita dengan tanda Sudah/Belum | Item → Form Timbang |
| form-timbang | Input Penimbangan | Catat berat | Nama+usia, tanggal (default hari ini), berat kg huruf besar, pratinjau status langsung, peringatan Perlu Rujukan, Simpan | Simpan → kembali + pesan "Tersimpan. Status: Naik" |
| perlu-rujukan | Perlu Rujukan | Daftar rujukan | Balita + dua berat terakhir | Item → Detail (tab Penimbangan) |
| dialog-imunisasi | Dialog Catat Imunisasi | Catat vaksin | Nama vaksin, pemilih tanggal (default hari ini), Batal/Catat | Tutup |
| pengingat-imunisasi | Pengingat Imunisasi | Vaksin yang perlu diberikan | Bagian **Terlambat** (merah, "DPT-HB-Hib 1, terlambat 2 bulan") dan **Sudah waktunya** (oranye, jatuh tempo: "IPV, jadwal usia 4 bulan"), dikelompokkan per balita; link Jadwal Imunisasi | Grup → Detail (tab Imunisasi) |
| kelola-data | Kelola Data | Cadangan & pulihkan | Penjelasan penyimpanan lokal, Cadangkan data, Pulihkan data, daftar Cadangan otomatis (Pulihkan/Bagikan), Muat ulang data contoh | Dialog konfirmasi |
| jadwal-imunisasi | Jadwal Imunisasi | Master vaksin | Daftar vaksin dan usia jadwal | Kembali |

Navigasi bawah (4 menu, ikon + teks): **Beranda, Balita, Timbang, Imunisasi**.

## Alur pengguna utama (jadi tes E2E Maestro)
1. **tambah-balita**: Balita → tab Orang Tua → Tambah → isi nama ibu/ayah/alamat/HP → Simpan → tab Balita → Tambah → pilih orang tua → isi nama, pilih L/P, tanggal lahir → Simpan → balita muncul di Detail.
2. **timbang-naik**: menu Timbang → ketuk Nadia (belum ditimbang bulan ini, timbangan terakhir bulan lalu) → ketik berat +300 g → pratinjau "naik 300 gram, Naik (N)" → Simpan → pesan "Tersimpan. Status: Naik" → Nadia bertanda Sudah.
3. **rujukan-tt**: menu Timbang → ketuk Kenzo (timbangan bulan lalu berstatus T, belum ditimbang bulan ini) → ketik berat yang sama/turun → pratinjau "Tidak Naik (T)" + peringatan "Perlu Rujukan" → Simpan → Beranda: kartu Perlu rujukan bertambah → daftar Perlu Rujukan memuat Kenzo.
4. **catat-imunisasi**: Imunisasi (Pengingat) → ketuk balita dengan vaksin terlambat → Catat → Catat (tanggal hari ini) → status jadi Sudah → kembali ke Pengingat, vaksin itu hilang.

## Model data (SQLite)
| Tabel | Kolom | Catatan |
|---|---|---|
| orang_tua | id INTEGER PK, nama_ibu TEXT NOT NULL, nama_ayah TEXT, alamat TEXT, no_hp TEXT | |
| balita | id PK, orang_tua_id FK → orang_tua ON DELETE CASCADE, nama, jenis_kelamin ('L'/'P'), tanggal_lahir TEXT (yyyy-MM-dd) | |
| penimbangan | id PK, balita_id FK ON DELETE CASCADE, tanggal_timbang TEXT, berat_gram INTEGER, bulan_kunci TEXT (yyyy-MM) | UNIQUE(balita_id, bulan_kunci) |
| jenis_imunisasi | id PK, nama, usia_jadwal_bulan, urutan | master, di-seed, tidak dicadangkan |
| catatan_imunisasi | id PK, balita_id FK ON DELETE CASCADE, jenis_imunisasi_id FK, tanggal_diberikan TEXT | UNIQUE(balita_id, jenis_imunisasi_id) |

`PRAGMA foreign_keys = ON` saat database dibuka.

Master vaksin: HB-0 (0), BCG (1), Polio 1 (1), DPT-HB-Hib 1 (2), Polio 2 (2), DPT-HB-Hib 2 (3), Polio 3 (3), DPT-HB-Hib 3 (4), Polio 4 (4), IPV (4), Campak/MR (9).

### Format cadangan JSON
```json
{
  "aplikasi": "posyandu-digital",
  "versi_format": 1,
  "jenis": "manual",
  "dibuat_pada": "2026-12-11T09:30:00.000",
  "data": { "orang_tua": [...], "balita": [...], "penimbangan": [...], "catatan_imunisasi": [...] }
}
```
Nama file: `posyandu-cadangan-manual-YYYY-MM-DD-HHmm.json` dan `posyandu-cadangan-otomatis-sebelum-pulihkan-YYYY-MM-DD-HHmm.json` (folder dokumen aplikasi, maks. 3 terbaru).

## Data contoh (seed, relatif ke hari ini)
| Balita | Orang tua | Kondisi |
|---|---|---|
| Rizky Pratama (L, ±10 bln) | Siti Aminah | Riwayat B, N, T, T → **Perlu Rujukan**; imunisasi sesuai usia |
| Aisyah Putri (P, ±7 bln) | Dewi Lestari | Riwayat B, N, N → sehat; imunisasi lengkap sesuai usia |
| Bima Saputra (L, ±6 bln) | Rina Wati | Ditimbang bulan ini; **beberapa imunisasi terlambat** |
| Nadia Zahra (P, ±15 bln) | Siti Aminah | Kakak Rizky (**orang tua dua anak**); **belum ditimbang bulan ini** |
| Kenzo Wijaya (L, ±4 bln) | Maya Sari | Riwayat B, N, T (terakhir bulan lalu); belum ditimbang bulan ini; vaksin bulan ke-4 jatuh tempo |
| Alya Ramadhani (P, ±1 minggu) | Nur Hidayah | **Bayi baru lahir**, HB-0 jatuh tempo, belum pernah ditimbang |

## Non-goals
- Login, akun, sinkronisasi cloud, multi-posyandu.
- Grafik KMS standar WHO / z-score (aturan dari dosen saja).
- Notifikasi push terjadwal (pengingat ada di dalam aplikasi).
- Rilis Play Store (APK release ditandatangani debug key).
- Pengujian iOS (tidak ada Mac).

## Pengujian
- Unit test `flutter test`: 18 kasus aturan bisnis dan cadangan (lihat README).
- E2E Maestro di emulator Android: 4 alur di atas + tur screenshot semua layar.
