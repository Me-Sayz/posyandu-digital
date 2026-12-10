import '../logic/imunisasi_rules.dart';
import '../logic/status_timbang.dart';
import '../logic/usia.dart';
import '../models/models.dart';

/// Status satu vaksin untuk satu balita, siap ditampilkan.
class VaksinBalita {
  const VaksinBalita({required this.jenis, required this.status, required this.catatan, required this.bulanLewat});
  final JenisImunisasi jenis;
  final StatusImunisasi status;
  final CatatanImunisasi? catatan;

  /// Berapa bulan lewat dari jadwal (untuk "Terlambat 2 bln").
  final int bulanLewat;
}

/// Semua informasi turunan seorang balita: usia, riwayat timbang + status, status vaksin.
/// Dihitung dari data mentah setiap kali data dimuat (tidak disimpan di database).
class InfoBalita {
  InfoBalita({
    required this.balita,
    required this.orangTua,
    required this.usiaBulan,
    required this.riwayat,
    required this.vaksin,
    required this.hariIni,
  });

  final Balita balita;
  final OrangTua orangTua;
  final int usiaBulan;

  /// Riwayat timbang urut dari yang paling lama.
  final List<HasilTimbang> riwayat;
  final List<VaksinBalita> vaksin;
  final DateTime hariIni;

  bool get perluRujukan => balitaPerluRujukan(riwayat);

  List<VaksinBalita> get vaksinTerlambat =>
      vaksin.where((v) => v.status == StatusImunisasi.terlambat).toList();

  bool get adaImunisasiTerlambat => vaksinTerlambat.isNotEmpty;

  /// Vaksin yang sudah waktunya diberikan (jatuh tempo, belum lewat batas terlambat).
  List<VaksinBalita> get vaksinJatuhTempo =>
      vaksin.where((v) => v.status == StatusImunisasi.jatuhTempo).toList();

  bool get adaImunisasiJatuhTempo => vaksinJatuhTempo.isNotEmpty;

  HasilTimbang? get timbanganTerakhir => riwayat.isEmpty ? null : riwayat.last;

  /// Timbangan pada bulan kalender yang sama dengan hari ini (jika ada).
  HasilTimbang? get timbanganBulanIni {
    final kunci = kunciBulan(hariIni);
    for (final r in riwayat) {
      if (kunciBulan(r.tanggal) == kunci) return r;
    }
    return null;
  }

  bool get sudahDitimbangBulanIni => timbanganBulanIni != null;
}

/// Potret seluruh data posyandu di HP ini. Datanya kecil (puluhan balita),
/// jadi aplikasi cukup memuat semuanya sekaligus lalu menghitung di memori.
class DataPosyandu {
  DataPosyandu({
    required this.orangTua,
    required this.balita,
    required this.penimbangan,
    required this.jenisImunisasi,
    required this.catatanImunisasi,
    required this.hariIni,
  }) {
    final ortuById = {for (final o in orangTua) o.id!: o};
    for (final b in balita) {
      final usia = hitungUsiaBulan(tanggalLahir: b.tanggalLahir, hariIni: hariIni);
      final riwayat = hitungRiwayat([
        for (final p in penimbangan.where((p) => p.balitaId == b.id))
          DataTimbang(id: p.id, tanggal: p.tanggalTimbang, beratGram: p.beratGram),
      ]);
      final catatanAnak = {
        for (final c in catatanImunisasi.where((c) => c.balitaId == b.id)) c.jenisImunisasiId: c,
      };
      final vaksin = [
        for (final j in jenisImunisasi)
          VaksinBalita(
            jenis: j,
            catatan: catatanAnak[j.id],
            status: statusImunisasi(
              usiaBulan: usia,
              usiaJadwalBulan: j.usiaJadwalBulan,
              sudahDicatat: catatanAnak.containsKey(j.id),
            ),
            bulanLewat: bulanLewatJadwal(usiaBulan: usia, usiaJadwalBulan: j.usiaJadwalBulan),
          ),
      ];
      _info[b.id!] = InfoBalita(
        balita: b,
        orangTua: ortuById[b.orangTuaId]!,
        usiaBulan: usia,
        riwayat: riwayat,
        vaksin: vaksin,
        hariIni: hariIni,
      );
    }
  }

  final List<OrangTua> orangTua;
  final List<Balita> balita;
  final List<Penimbangan> penimbangan;
  final List<JenisImunisasi> jenisImunisasi;
  final List<CatatanImunisasi> catatanImunisasi;
  final DateTime hariIni;

  final Map<int, InfoBalita> _info = {};

  /// Semua balita, urut nama.
  List<InfoBalita> get semua => _info.values.toList()
    ..sort((a, b) => a.balita.nama.toLowerCase().compareTo(b.balita.nama.toLowerCase()));

  InfoBalita? info(int balitaId) => _info[balitaId];

  List<InfoBalita> get perluRujukan => semua.where((i) => i.perluRujukan).toList();
  List<InfoBalita> get imunisasiTerlambat => semua.where((i) => i.adaImunisasiTerlambat).toList();
  List<InfoBalita> get imunisasiJatuhTempo => semua.where((i) => i.adaImunisasiJatuhTempo).toList();
  int get jumlahDitimbangBulanIni => semua.where((i) => i.sudahDitimbangBulanIni).length;

  int jumlahAnak(int orangTuaId) => balita.where((b) => b.orangTuaId == orangTuaId).length;

  /// Nama anak-anak seorang orang tua, urut abjad.
  List<String> namaAnak(int orangTuaId) =>
      (balita.where((b) => b.orangTuaId == orangTuaId).map((b) => b.nama).toList()..sort());

  OrangTua? orangTuaById(int id) {
    for (final o in orangTua) {
      if (o.id == id) return o;
    }
    return null;
  }
}
