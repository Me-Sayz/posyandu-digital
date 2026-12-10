import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../logic/usia.dart';
import 'database_helper.dart';
import 'repository.dart';

/// Penanda wajib di setiap file cadangan aplikasi ini.
const String penandaAplikasi = 'posyandu-digital';
const int versiFormatCadangan = 1;
const String awalanManual = 'posyandu-cadangan-manual-';
const String awalanOtomatis = 'posyandu-cadangan-otomatis-sebelum-pulihkan-';

/// Jumlah cadangan otomatis yang disimpan. Yang lebih lama dihapus.
const int maksCadanganOtomatis = 3;

/// Tabel yang ikut dicadangkan. Master jenis_imunisasi TIDAK ikut (selalu dari seed).
const tabelCadangan = ['orang_tua', 'balita', 'penimbangan', 'catatan_imunisasi'];

const _kolomWajib = {
  'orang_tua': {'id': int, 'nama_ibu': String},
  'balita': {'id': int, 'orang_tua_id': int, 'nama': String, 'jenis_kelamin': String, 'tanggal_lahir': String},
  'penimbangan': {'id': int, 'balita_id': int, 'tanggal_timbang': String, 'berat_gram': int},
  'catatan_imunisasi': {'id': int, 'balita_id': int, 'jenis_imunisasi_id': int, 'tanggal_diberikan': String},
};

enum JenisCadangan { manual, otomatis }

/// File yang ditolak karena bukan cadangan aplikasi ini atau isinya rusak.
class CadanganTidakValid implements Exception {
  const CadanganTidakValid(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

/// Pemulihan dibatalkan karena cadangan otomatis data lama gagal dibuat.
class CadanganOtomatisGagal implements Exception {
  const CadanganOtomatisGagal(this.sebab);
  final Object sebab;
  @override
  String toString() => 'Cadangan otomatis gagal dibuat, pemulihan dibatalkan. ($sebab)';
}

/// Isi file cadangan yang sudah lolos validasi.
class IsiCadangan {
  const IsiCadangan({required this.jenis, required this.dibuatPada, required this.data});
  final JenisCadangan jenis;
  final DateTime dibuatPada;
  final Map<String, List<Map<String, Object?>>> data;

  int jumlah(String tabel) => data[tabel]?.length ?? 0;
}

/// Info satu file cadangan otomatis untuk ditampilkan di layar Kelola Data.
class InfoFileCadangan {
  const InfoFileCadangan({required this.file, required this.dibuatPada, required this.jumlahBalita});
  final File file;
  final DateTime dibuatPada;
  final int jumlahBalita;
  String get namaFile => p.basename(file.path);
}

String _dua(int n) => n.toString().padLeft(2, '0');

/// Contoh: posyandu-cadangan-manual-2026-12-11-0930.json
String namaFileCadangan(JenisCadangan jenis, DateTime waktu) {
  final awalan = jenis == JenisCadangan.manual ? awalanManual : awalanOtomatis;
  return '$awalan${waktu.year}-${_dua(waktu.month)}-${_dua(waktu.day)}-${_dua(waktu.hour)}${_dua(waktu.minute)}.json';
}

class BackupService {
  BackupService(
    this.helper, {
    Future<Directory> Function()? folderOtomatis,
    Future<Directory> Function()? folderSementara,
  })  : _folderOtomatis = folderOtomatis ?? _folderOtomatisBawaan,
        _folderSementara = folderSementara ?? getTemporaryDirectory;

  final DatabaseHelper helper;
  final Future<Directory> Function() _folderOtomatis;
  final Future<Directory> Function() _folderSementara;

  static Future<Directory> _folderOtomatisBawaan() async {
    final dok = await getApplicationDocumentsDirectory();
    return Directory(p.join(dok.path, 'cadangan_otomatis'));
  }

  // ---------- Ekspor ----------

  /// Membuat isi cadangan (Map JSON) dari seluruh data sekarang.
  Future<Map<String, Object?>> buatIsiCadangan(JenisCadangan jenis, DateTime waktu) async {
    final db = await helper.database;
    final data = <String, Object?>{};
    for (final tabel in tabelCadangan) {
      data[tabel] = await db.query(tabel, orderBy: 'id');
    }
    return {
      'aplikasi': penandaAplikasi,
      'versi_format': versiFormatCadangan,
      'jenis': jenis.name,
      'dibuat_pada': waktu.toIso8601String(),
      'data': data,
    };
  }

  /// CADANGAN MANUAL: tulis file JSON ke folder sementara, lalu file ini dibagikan (share_plus).
  Future<File> buatCadanganManual(DateTime waktu) async {
    final folder = await _folderSementara();
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, namaFileCadangan(JenisCadangan.manual, waktu)));
    final isi = await buatIsiCadangan(JenisCadangan.manual, waktu);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(isi), flush: true);
    return file;
  }

  /// CADANGAN OTOMATIS: dibuat di folder dokumen aplikasi sebelum memulihkan data.
  /// Hanya [maksCadanganOtomatis] file terbaru yang disimpan.
  Future<File> buatCadanganOtomatis(DateTime waktu) async {
    final folder = await _folderOtomatis();
    await folder.create(recursive: true);
    final dasar = namaFileCadangan(JenisCadangan.otomatis, waktu);
    var file = File(p.join(folder.path, dasar));
    // Jika dua kali dalam menit yang sama, beri akhiran -2, -3, ...
    for (var n = 2; await file.exists(); n++) {
      file = File(p.join(folder.path, dasar.replaceFirst('.json', '-$n.json')));
    }
    final isi = await buatIsiCadangan(JenisCadangan.otomatis, waktu);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(isi), flush: true);
    await _hapusCadanganOtomatisLama();
    return file;
  }

  Future<List<File>> _fileOtomatisUrutTerbaru() async {
    final folder = await _folderOtomatis();
    if (!await folder.exists()) return [];
    final files = await folder
        .list()
        .where((e) => e is File && p.basename(e.path).startsWith(awalanOtomatis) && e.path.endsWith('.json'))
        .cast<File>()
        .toList();
    String kunci(File f) {
      // "2026-12-11-0930" atau "2026-12-11-0930-2" -> urutkan waktu lalu akhiran.
      final inti = p.basenameWithoutExtension(f.path).substring(awalanOtomatis.length);
      final bagian = inti.split('-');
      final akhiran = bagian.length > 4 ? int.tryParse(bagian[4]) ?? 0 : 1;
      return '${bagian.take(4).join('-')}-${akhiran.toString().padLeft(4, '0')}';
    }

    files.sort((a, b) => kunci(b).compareTo(kunci(a)));
    return files;
  }

  Future<void> _hapusCadanganOtomatisLama() async {
    final files = await _fileOtomatisUrutTerbaru();
    for (final f in files.skip(maksCadanganOtomatis)) {
      await f.delete();
    }
  }

  /// Daftar cadangan otomatis, terbaru di atas.
  Future<List<InfoFileCadangan>> daftarCadanganOtomatis() async {
    final hasil = <InfoFileCadangan>[];
    for (final f in await _fileOtomatisUrutTerbaru()) {
      try {
        final isi = bacaCadangan(await f.readAsString());
        hasil.add(InfoFileCadangan(file: f, dibuatPada: isi.dibuatPada, jumlahBalita: isi.jumlah('balita')));
      } on CadanganTidakValid {
        // File rusak dilewati saja.
      }
    }
    return hasil;
  }

  // ---------- Validasi ----------

  /// Membaca dan memvalidasi teks JSON. Melempar [CadanganTidakValid] dengan pesan yang jelas.
  static IsiCadangan bacaCadangan(String teks) {
    Object? json;
    try {
      json = jsonDecode(teks);
    } on FormatException {
      throw const CadanganTidakValid('File ini bukan file cadangan Posyandu Digital (bukan JSON).');
    }
    if (json is! Map<String, Object?> || json['aplikasi'] != penandaAplikasi) {
      throw const CadanganTidakValid('File ini bukan file cadangan Posyandu Digital.');
    }
    if (json['versi_format'] != versiFormatCadangan) {
      throw CadanganTidakValid('Versi file cadangan (${json['versi_format']}) tidak didukung aplikasi ini.');
    }
    final teksJenis = json['jenis'];
    final jenis = JenisCadangan.values.where((j) => j.name == teksJenis).firstOrNull;
    if (jenis == null) throw const CadanganTidakValid('Jenis cadangan tidak dikenal.');
    final dibuat = DateTime.tryParse('${json['dibuat_pada']}');
    if (dibuat == null) throw const CadanganTidakValid('Tanggal pembuatan cadangan tidak terbaca.');
    final dataJson = json['data'];
    if (dataJson is! Map<String, Object?>) throw const CadanganTidakValid('Isi data cadangan tidak ditemukan.');

    final data = <String, List<Map<String, Object?>>>{};
    for (final tabel in tabelCadangan) {
      final baris = dataJson[tabel];
      if (baris is! List) throw CadanganTidakValid('Bagian "$tabel" tidak ada di file cadangan.');
      data[tabel] = [];
      for (final b in baris) {
        if (b is! Map<String, Object?>) throw CadanganTidakValid('Isi "$tabel" rusak.');
        for (final MapEntry(key: kolom, value: tipe) in _kolomWajib[tabel]!.entries) {
          final v = b[kolom];
          final cocok = tipe == int ? v is int : v is String;
          if (!cocok) throw CadanganTidakValid('Kolom "$kolom" di "$tabel" kosong atau salah.');
        }
        data[tabel]!.add(Map.of(b));
      }
    }
    // Cek hubungan antar tabel supaya impor tidak gagal di tengah jalan.
    final idOrtu = data['orang_tua']!.map((e) => e['id']).toSet();
    final idBalita = data['balita']!.map((e) => e['id']).toSet();
    if (data['balita']!.any((b) => !idOrtu.contains(b['orang_tua_id']))) {
      throw const CadanganTidakValid('Ada balita tanpa orang tua di file cadangan.');
    }
    if ([...data['penimbangan']!, ...data['catatan_imunisasi']!].any((r) => !idBalita.contains(r['balita_id']))) {
      throw const CadanganTidakValid('Ada catatan untuk balita yang tidak ada di file cadangan.');
    }
    return IsiCadangan(jenis: jenis, dibuatPada: dibuat, data: data);
  }

  // ---------- Pulihkan ----------

  /// Memulihkan data dengan mode GANTI (bukan gabung):
  /// 1. buat cadangan otomatis data sekarang (jika gagal, BATAL dan data tidak disentuh);
  /// 2. hapus semua data lalu impor isi file dalam SATU transaksi (gagal = rollback).
  /// Mengembalikan file cadangan otomatis yang dibuat.
  Future<File> pulihkan(IsiCadangan isi, DateTime waktu) async {
    final File cadanganLama;
    try {
      cadanganLama = await buatCadanganOtomatis(waktu);
    } catch (e) {
      throw CadanganOtomatisGagal(e);
    }
    final db = await helper.database;
    await db.transaction((txn) async {
      await Repository.hapusSemuaData(txn);
      for (final tabel in tabelCadangan) {
        for (final baris in isi.data[tabel]!) {
          final row = Map<String, Object?>.of(baris);
          if (tabel == 'penimbangan') {
            row['bulan_kunci'] = kunciBulan(DateTime.parse(row['tanggal_timbang'] as String));
          }
          await txn.insert(tabel, row);
        }
      }
    });
    return cadanganLama;
  }
}
