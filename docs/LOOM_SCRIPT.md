# Naskah Video Demo (Loom): Posyandu Digital

**Durasi target:** 8 sampai 9 menit (batas 5 sampai 10 menit).
**Kelompok 3 (Kesehatan):** Surya Adi Prayoga, Gusti Ngurah Fajar Aditya Darma Putra, Moch. Gilang Romadhon.

## Persiapan sebelum merekam
1. Nyalakan emulator Android (AVD `Pixel_8`) lalu pasang aplikasi: `flutter run` dari folder `app/` (atau `adb install -r dist/posyandu-digital-1.0.0-release.apk`).
2. Di aplikasi: **Kelola Data → Muat ulang data contoh**, supaya datanya sama dengan naskah ini (6 balita).
3. Buka terminal di folder `app/` untuk menjalankan `flutter test`.
4. Siapkan Loom: rekam layar penuh + kamera kecil. Tampilkan emulator dan terminal berdampingan.
5. Pembagian bicara:
   - **Surya**: pembukaan + Modul 1 (data balita & orang tua)
   - **Gusti**: Modul 2 (penimbangan, status, rujukan, grafik) + unit test
   - **Gilang**: Modul 3 (imunisasi) + Kelola Data + desain ramah lansia + penutup

---

## 1. Pembukaan (0:00 – 0:45) · Surya
> "Assalamualaikum, selamat pagi. Kami Kelompok 3 dengan tema Kesehatan: saya Surya, bersama Gusti dan Gilang. Kami membuat **Posyandu Digital**, aplikasi Android dengan Flutter untuk kader posyandu. Aplikasi ini mencatat data balita, hasil timbang bulanan, dan jadwal imunisasi.
> Penggunanya kebanyakan ibu-ibu kader berusia 40 sampai 60 tahun, jadi kami membuat huruf besar, tombol besar, dan status yang selalu ditulis dengan kata.
> Semua data tersimpan **offline di HP** memakai SQLite, tanpa login dan tanpa internet."

Tampilkan: Beranda di emulator.

## 2. Unit test aturan bisnis (0:45 – 1:45) · Gusti
> "Sebelum demo, kami tunjukkan dulu bahwa aturan dari dosen sudah diuji otomatis."

Jalankan di terminal:
```
flutter test
```
> "Ada 46 test, dan semuanya lulus. Tiga contoh dari dosen ada di test nomor 1 sampai 3: 8.000 ke 8.300 gram hasilnya N, 8.000 ke 8.100 gram hasilnya T, dan T lalu T hasilnya Perlu Rujukan. Kami juga menguji kasus batas: naik tepat 200 gram tetap N, B lalu T bukan rujukan, T-N-T bukan rujukan, dan T-T-T rujukan.
> Semua aturan ada di folder `lib/logic` sebagai fungsi murni. Tanggal hari ini dikirim sebagai parameter, jadi bisa diuji tanpa menunggu tanggal sungguhan."

Tampilkan sebentar `lib/logic/status_timbang.dart` (fungsi `hitungStatus` dan `cekRujukan`).

## 3. Modul 1: Data balita & orang tua (1:45 – 3:15) · Surya
1. Beranda → menu **Balita**. "Daftar balita ini punya pencarian nama dan filter Perlu Rujukan dan Imunisasi Terlambat." Ketuk filter **Perlu Rujukan** → tampil Rizky, lalu kembali ke **Semua**.
2. Tab **Orang Tua** → "Bu Siti Aminah punya dua anak." → **Tambah orang tua**: isi *Ratna Dewi*, *Hendra Gunawan*, alamat, no HP (keyboard angka telepon) → **Simpan**.
3. Tab **Balita** → **Tambah balita** → pilih orang tua *Ratna Dewi* → nama *Putri Ayu* → ketuk tombol besar **Perempuan** → tanggal lahir lewat kalender → **Simpan**.
> "Jenis kelamin memakai dua tombol besar, bukan dropdown. Tanggal lahir tidak bisa di masa depan."
4. Halaman Detail Putri Ayu terbuka. Tab **Profil**: tunjukkan tombol **Ubah** dan **Hapus**. Ketuk Hapus untuk menunjukkan dialog konfirmasi yang menyebut data apa saja yang ikut terhapus, lalu **Batal**.

## 4. Modul 2: Penimbangan (3:15 – 5:30) · Gusti
1. Menu **Timbang** → "Di sini kelihatan siapa yang sudah dan belum ditimbang bulan ini: 3 dari 6."
2. **B → N**: ketuk **Putri Ayu** (balita baru). Ketik `4,2` → pratinjau "Belum ada timbangan sebelumnya, Timbangan Pertama (B)". **Simpan** → pesan "Tersimpan. Status: Timbangan Pertama".
3. Ketuk **Nadia** → ketik `10,1` → pratinjau langsung: **"Bulan lalu 9,8 kg, naik 300 gram · Naik (N)"**. **Simpan** → "Tersimpan. Status: Naik".
> "Kader mengetik kg dengan koma seperti angka di dacin. Aplikasi menyimpannya dalam gram."
4. Validasi: buka **Putri Ayu** lagi → muncul peringatan "Sudah ditimbang ... satu kali dalam sebulan". Kembali.
5. Validasi berat: ketuk **Kenzo**, ketik `51` → **Simpan** → dialog **"Maksudnya 5,1 kg?"** → **Ya, 5,1 kg**.
6. **T → T → Perlu Rujukan**: pratinjau Kenzo sekarang "Bulan lalu 5,1 kg, berat tetap · Tidak Naik (T)" dan muncul kotak merah **Perlu Rujukan** *sebelum* disimpan. **Simpan** → "Tersimpan. Status: Tidak Naik. Perlu Rujukan!".
7. Menu **Beranda** → kartu merah sekarang **"Perlu rujukan: 2 balita"** → ketuk → daftar Perlu Rujukan berisi Rizky dan Kenzo dengan dua timbangan terakhir.
8. Ketuk **Rizky** → tab **Penimbangan**: grafik garis dengan titik **hijau = Naik, merah = Tidak Naik, abu-abu = Pertama**. Riwayat: tanggal, berat, selisih gram, dan status dalam kata + kode.
> "Status tidak disimpan di database. Status dihitung ulang dari riwayat setiap kali dibuka, jadi tetap benar kalau ada data lama yang dihapus."

## 5. Modul 3: Imunisasi (5:30 – 6:50) · Gilang
1. Menu **Imunisasi** → "Pengingat ini mengelompokkan vaksin yang terlambat per balita. Contohnya Bima: BCG terlambat 5 bulan, DPT-HB-Hib 1 terlambat 4 bulan."
> "Terlambat artinya usia sudah lewat 1 bulan dari jadwal dan belum dicatat. Batas 1 bulan ini kami jadikan konstanta di kode."
2. Ketuk ikon kalender → **Jadwal Imunisasi** (master vaksin). Kembali.
3. Ketuk **Bima** → langsung ke tab **Imunisasi**. Tunjukkan 4 status: **Sudah** (HB-0 + tanggal), **Terlambat X bln**, dan **Belum waktunya** (Campak/MR). Buka **Alya** (bayi baru lahir) untuk status **Jatuh tempo** HB-0.
4. Kembali ke Bima → **Catat** pada BCG → dialog tanggal (default hari ini, tidak bisa sebelum lahir/masa depan) → **Catat** → status jadi **Sudah**.
5. Kembali ke **Pengingat** → BCG sudah hilang dari daftar Bima.

## 6. Kelola Data: cadangan & pulihkan (6:50 – 8:10) · Gilang
1. Beranda → ikon ⚙ **Kelola Data**. "Data hanya tersimpan di HP ini. Kalau aplikasi dihapus, data hilang, jadi kami sediakan cadangan."
2. **Cadangkan data** → peringatan data pribadi → **Lanjut** → menu bagikan HP muncul (Google Drive/WhatsApp/simpan ke penyimpanan). Simpan ke folder **Download** (pilih "Simpan ke perangkat"/Files).
   Nama file: `posyandu-cadangan-manual-YYYY-MM-DD-HHmm.json`.
3. Ubah data sedikit, misalnya hapus balita Putri Ayu.
4. **Pulihkan data** → pilih file tadi → tampil **ringkasan isi file vs data sekarang** + peringatan "Semua data di HP ini akan DIGANTI..." → **Ganti data** → "Data berhasil dipulihkan. Data lama disimpan sebagai cadangan otomatis."
5. Tunjukkan bagian **Cadangan otomatis**: muncul satu entri (tanggal, jam, jumlah balita) dengan tombol **Pulihkan** dan **Bagikan**.
> "Cadangan manual dibuat oleh kader dan dibagikan ke luar HP. Cadangan otomatis dibuat aplikasi sebelum memulihkan, disimpan 3 terbaru di dalam aplikasi, jadi data lama tidak hilang kalau salah pilih file. Mode pulihkan adalah GANTI, bukan gabung. Jika cadangan otomatis gagal dibuat, pemulihan dibatalkan. Impor berjalan dalam satu transaksi database: kalau gagal, data lama tetap utuh. Semua ini juga ada di unit test nomor 15 sampai 18."

## 7. Desain ramah lansia (8:10 – 8:40) · Gilang
> "Prinsip desain kami: huruf isi minimal 18, judul 24 ke atas, tombol minimal 56 dp dan tombol utama selebar layar. Status selalu kata + ikon + warna, dengan warna konsisten: hijau Naik/Sudah, oranye Tidak Naik/Jatuh tempo, merah hanya untuk peringatan, abu-abu untuk Pertama/Belum waktunya. Tidak ada gestur tersembunyi seperti geser untuk hapus, semua hapus pakai konfirmasi. Kami juga menguji otomatis bahwa layar tetap rapi saat ukuran huruf HP diperbesar dua kali."

(Opsional: Pengaturan Android → Tampilan → Ukuran font maksimal, lalu tunjukkan Beranda.)

## 8. Penutup (8:40 – 9:00) · Surya
> "Kode iOS sudah siap tetapi belum diuji karena kami tidak punya Mac. Langkahnya ada di `docs/IOS_SETUP.md`. Kode lengkap, APK, dan dokumentasi ada di repo GitHub kami. Terima kasih."
