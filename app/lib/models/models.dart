// Model data. Setiap kelas mencerminkan satu tabel SQLite (lihat lib/data/database_helper.dart).
// Tanggal disimpan sebagai teks "yyyy-MM-dd".

String tanggalKeTeks(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

DateTime teksKeTanggal(String s) => DateTime.parse(s);

class OrangTua {
  const OrangTua({
    this.id,
    required this.namaIbu,
    this.namaAyah = '',
    this.alamat = '',
    this.noHp = '',
  });

  final int? id;
  final String namaIbu;
  final String namaAyah;
  final String alamat;
  final String noHp;

  /// Contoh: "Siti Aminah / Ahmad Fauzi".
  String get namaLengkap => namaAyah.isEmpty ? namaIbu : '$namaIbu / $namaAyah';

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama_ibu': namaIbu,
        'nama_ayah': namaAyah,
        'alamat': alamat,
        'no_hp': noHp,
      };

  factory OrangTua.fromMap(Map<String, Object?> m) => OrangTua(
        id: m['id'] as int?,
        namaIbu: m['nama_ibu'] as String,
        namaAyah: (m['nama_ayah'] as String?) ?? '',
        alamat: (m['alamat'] as String?) ?? '',
        noHp: (m['no_hp'] as String?) ?? '',
      );
}

class Balita {
  const Balita({
    this.id,
    required this.orangTuaId,
    required this.nama,
    required this.jenisKelamin,
    required this.tanggalLahir,
  });

  final int? id;
  final int orangTuaId;
  final String nama;

  /// 'L' atau 'P'.
  final String jenisKelamin;
  final DateTime tanggalLahir;

  bool get lakiLaki => jenisKelamin == 'L';
  String get teksJenisKelamin => lakiLaki ? 'Laki-laki' : 'Perempuan';

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'orang_tua_id': orangTuaId,
        'nama': nama,
        'jenis_kelamin': jenisKelamin,
        'tanggal_lahir': tanggalKeTeks(tanggalLahir),
      };

  factory Balita.fromMap(Map<String, Object?> m) => Balita(
        id: m['id'] as int?,
        orangTuaId: m['orang_tua_id'] as int,
        nama: m['nama'] as String,
        jenisKelamin: m['jenis_kelamin'] as String,
        tanggalLahir: teksKeTanggal(m['tanggal_lahir'] as String),
      );
}

class Penimbangan {
  const Penimbangan({
    this.id,
    required this.balitaId,
    required this.tanggalTimbang,
    required this.beratGram,
  });

  final int? id;
  final int balitaId;
  final DateTime tanggalTimbang;

  /// Berat selalu disimpan dalam gram (bilangan bulat).
  final int beratGram;

  factory Penimbangan.fromMap(Map<String, Object?> m) => Penimbangan(
        id: m['id'] as int?,
        balitaId: m['balita_id'] as int,
        tanggalTimbang: teksKeTanggal(m['tanggal_timbang'] as String),
        beratGram: m['berat_gram'] as int,
      );
}

class JenisImunisasi {
  const JenisImunisasi({
    required this.id,
    required this.nama,
    required this.usiaJadwalBulan,
    required this.urutan,
  });

  final int id;
  final String nama;
  final int usiaJadwalBulan;
  final int urutan;

  factory JenisImunisasi.fromMap(Map<String, Object?> m) => JenisImunisasi(
        id: m['id'] as int,
        nama: m['nama'] as String,
        usiaJadwalBulan: m['usia_jadwal_bulan'] as int,
        urutan: m['urutan'] as int,
      );
}

class CatatanImunisasi {
  const CatatanImunisasi({
    this.id,
    required this.balitaId,
    required this.jenisImunisasiId,
    required this.tanggalDiberikan,
  });

  final int? id;
  final int balitaId;
  final int jenisImunisasiId;
  final DateTime tanggalDiberikan;

  factory CatatanImunisasi.fromMap(Map<String, Object?> m) => CatatanImunisasi(
        id: m['id'] as int?,
        balitaId: m['balita_id'] as int,
        jenisImunisasiId: m['jenis_imunisasi_id'] as int,
        tanggalDiberikan: teksKeTanggal(m['tanggal_diberikan'] as String),
      );
}
