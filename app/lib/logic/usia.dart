// Perhitungan usia dalam bulan penuh. Fungsi murni: "hari ini" dikirim sebagai parameter.

/// Usia dalam bulan penuh.
///
/// Rumus: (tahunIni - tahunLahir) * 12 + (bulanIni - bulanLahir),
/// dikurangi 1 jika tanggal hari ini masih lebih kecil dari tanggal lahir.
/// Contoh: lahir 15 Mar 2026 -> 8 bulan pada 14 Des 2026, 9 bulan pada 15 Des 2026.
int hitungUsiaBulan({required DateTime tanggalLahir, required DateTime hariIni}) {
  var bulan = (hariIni.year - tanggalLahir.year) * 12 + (hariIni.month - tanggalLahir.month);
  if (hariIni.day < tanggalLahir.day) bulan -= 1;
  return bulan < 0 ? 0 : bulan;
}

/// Kunci bulan kalender, misalnya "2026-12". Dipakai untuk aturan
/// "maksimal satu penimbangan per balita per bulan".
String kunciBulan(DateTime tanggal) =>
    '${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}';

/// Membuang jam/menit, supaya perbandingan tanggal adil.
DateTime hanyaTanggal(DateTime t) => DateTime(t.year, t.month, t.day);
