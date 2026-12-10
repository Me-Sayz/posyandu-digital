# Brief: Posyandu Digital

**Tugas kelompok Pemrograman Mobile, Kelompok 3 (Kesehatan)**
Surya Adi Prayoga, Gusti Ngurah Fajar Aditya Darma Putra, Moch. Gilang Romadhon.

## Nama app
Posyandu Digital (`android:label` dan `CFBundleDisplayName`). Package: `id.posyandu.posyandu_digital`.

## Target pengguna
Kader posyandu, kebanyakan ibu-ibu usia 40 sampai 60 tahun. Mereka memakai HP Android kelas menengah, sering dengan ukuran huruf sistem yang diperbesar, dan tidak terbiasa mengetik panjang.

## Masalah
Pencatatan posyandu masih di buku/KMS kertas. Kader sulit melihat dengan cepat balita mana yang berat badannya tidak naik dua kali berturut-turut (perlu dirujuk) dan imunisasi mana yang sudah terlambat.

## Fitur inti (3 modul)
1. **Modul 1: Data balita dan orang tua.** Tambah, ubah, hapus (cascade dengan konfirmasi), cari, filter.
2. **Modul 2: Penimbangan bulanan.** Input berat dalam kg (koma desimal), pratinjau status langsung (B/N/T), tanda Perlu Rujukan, grafik berat badan, daftar timbang bulan ini.
3. **Modul 3: Imunisasi.** Status per vaksin (Sudah / Belum waktunya / Jatuh tempo / Terlambat), catat imunisasi, pengingat imunisasi terlambat.
4. **Kelola Data.** Cadangan manual (JSON + bagikan), pulihkan (mode ganti) dengan cadangan otomatis sebelum pulihkan (maks. 3), muat ulang data contoh.

## Gaya visual
Tema terang, warna utama hijau tosca tenang, kontras tinggi, huruf besar (isi ≥ 18sp, judul ≥ 24sp), tombol ≥ 56dp, status selalu kata + ikon + warna.

## Login
Tidak ada. Satu HP = satu posyandu. Tidak ada akun dan tidak ada secret.

## Data
Lokal offline di SQLite (sqflite): orang_tua, balita, penimbangan, jenis_imunisasi (master, seed), catatan_imunisasi.

## Platform
Android diuji (emulator `Pixel_8`, Android 37, x86_64). iOS: kode disiapkan (`--platforms ios,android`) tetapi tidak dibangun/diuji karena tidak ada Mac.

## Penyesuaian dari skill default (diminta user)
- Windows 11, tanpa Mac: semua langkah iOS dilewati, script disesuaikan (Chrome Windows, liveview via adb dalam Node).
- Supabase diganti sqflite lokal; tidak ada `.env`.
- Tambahan: unit test aturan bisnis (`flutter test`), README.md, docs/IOS_SETUP.md, docs/LOOM_SCRIPT.md.
- Commit berbahasa Indonesia per modul, di branch `main`. Push ke GitHub menunggu URL dan izin user.
