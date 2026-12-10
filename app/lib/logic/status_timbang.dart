// Aturan status timbang (dari dosen) + interpretasi kelompok.
// Semua fungsi di file ini MURNI: tidak membaca database dan tidak memanggil DateTime.now().

/// Kenaikan minimal supaya dianggap Naik (N). Tepat 200 gram = Naik.
const int kenaikanMinimalGram = 200;

/// Status satu kali penimbangan.
enum StatusTimbang {
  baru('B', 'Timbangan Pertama'),
  naik('N', 'Naik'),
  tidakNaik('T', 'Tidak Naik');

  const StatusTimbang(this.kode, this.label);

  /// Kode singkat seperti di KMS: B, N, atau T.
  final String kode;

  /// Label dalam kata untuk kader, misalnya "Naik".
  final String label;

  /// Contoh: "Naik (N)".
  String get labelLengkap => '$label ($kode)';
}

/// Menghitung status satu penimbangan.
///
/// [beratSebelumnyaGram] adalah berat pada penimbangan TERAKHIR sebelumnya
/// (null jika ini penimbangan pertama).
StatusTimbang hitungStatus({
  required int? beratSebelumnyaGram,
  required int beratSekarangGram,
}) {
  if (beratSebelumnyaGram == null) return StatusTimbang.baru;
  final selisih = beratSekarangGram - beratSebelumnyaGram;
  return selisih >= kenaikanMinimalGram ? StatusTimbang.naik : StatusTimbang.tidakNaik;
}

/// Perlu Rujukan = status sekarang T DAN status penimbangan sebelumnya juga T.
bool cekRujukan({
  required StatusTimbang? statusSebelumnya,
  required StatusTimbang statusSekarang,
}) {
  return statusSekarang == StatusTimbang.tidakNaik &&
      statusSebelumnya == StatusTimbang.tidakNaik;
}

/// Satu baris riwayat timbang yang sudah dihitung statusnya.
class HasilTimbang {
  const HasilTimbang({
    required this.tanggal,
    required this.beratGram,
    required this.selisihGram,
    required this.status,
    required this.perluRujukan,
    this.id,
  });

  final int? id;
  final DateTime tanggal;
  final int beratGram;

  /// Selisih dengan timbangan sebelumnya (null untuk timbangan pertama).
  final int? selisihGram;
  final StatusTimbang status;
  final bool perluRujukan;
}

/// Data mentah satu penimbangan (input untuk [hitungRiwayat]).
class DataTimbang {
  const DataTimbang({required this.tanggal, required this.beratGram, this.id});
  final int? id;
  final DateTime tanggal;
  final int beratGram;
}

/// Menghitung status B/N/T dan tanda rujukan untuk SELURUH riwayat seorang balita.
/// Status tidak disimpan di database; selalu dihitung ulang dari riwayat ini,
/// jadi tetap benar walaupun data lama diubah atau dihapus.
List<HasilTimbang> hitungRiwayat(List<DataTimbang> data) {
  final urut = [...data]..sort((a, b) => a.tanggal.compareTo(b.tanggal));
  final hasil = <HasilTimbang>[];
  for (final item in urut) {
    final sebelumnya = hasil.isEmpty ? null : hasil.last;
    final status = hitungStatus(
      beratSebelumnyaGram: sebelumnya?.beratGram,
      beratSekarangGram: item.beratGram,
    );
    hasil.add(HasilTimbang(
      id: item.id,
      tanggal: item.tanggal,
      beratGram: item.beratGram,
      selisihGram: sebelumnya == null ? null : item.beratGram - sebelumnya.beratGram,
      status: status,
      perluRujukan: cekRujukan(statusSebelumnya: sebelumnya?.status, statusSekarang: status),
    ));
  }
  return hasil;
}

/// Balita perlu rujukan jika penimbangan TERAKHIR-nya bertanda rujukan.
bool balitaPerluRujukan(List<HasilTimbang> riwayat) =>
    riwayat.isNotEmpty && riwayat.last.perluRujukan;
