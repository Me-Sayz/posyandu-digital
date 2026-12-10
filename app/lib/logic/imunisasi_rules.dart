// Aturan status imunisasi. Fungsi murni, tanpa database dan tanpa DateTime.now().

/// Batas terlambat: imunisasi terlambat jika usia sudah lewat 1 bulan dari jadwal.
const int batasTerlambatBulan = 1;

enum StatusImunisasi {
  sudah('Sudah'),
  belumWaktunya('Belum waktunya'),
  jatuhTempo('Jatuh tempo'),
  terlambat('Terlambat');

  const StatusImunisasi(this.label);
  final String label;
}

/// Status satu vaksin untuk seorang balita.
///
/// - Sudah: vaksin sudah dicatat.
/// - Belum waktunya: usia < jadwal.
/// - Jatuh tempo: jadwal <= usia < jadwal + batas.
/// - Terlambat: usia >= jadwal + batas.
StatusImunisasi statusImunisasi({
  required int usiaBulan,
  required int usiaJadwalBulan,
  required bool sudahDicatat,
}) {
  if (sudahDicatat) return StatusImunisasi.sudah;
  if (usiaBulan < usiaJadwalBulan) return StatusImunisasi.belumWaktunya;
  if (usiaBulan < usiaJadwalBulan + batasTerlambatBulan) return StatusImunisasi.jatuhTempo;
  return StatusImunisasi.terlambat;
}

/// Berapa bulan sudah lewat dari jadwal (untuk teks "Terlambat 2 bln").
int bulanLewatJadwal({required int usiaBulan, required int usiaJadwalBulan}) =>
    usiaBulan - usiaJadwalBulan;
