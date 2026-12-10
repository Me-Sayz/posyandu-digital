import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed.dart';

/// Membuka database SQLite lokal dan membuat tabel saat pertama kali dipakai.
/// Semua data hanya ada di HP ini (offline, tanpa server).
class DatabaseHelper {
  DatabaseHelper({this.namaFile = 'posyandu.db', this.factory, this.isiDataContoh = adaDataContoh});

  /// Saklar build: `--dart-define=DATA_CONTOH=false` membuat versi kosong (untuk dipakai sungguhan).
  static const adaDataContoh = bool.fromEnvironment('DATA_CONTOH', defaultValue: true);

  final String namaFile;

  /// Bisa diganti di unit test (sqflite_common_ffi). Null = sqflite bawaan HP.
  final DatabaseFactory? factory;

  /// Isi data contoh otomatis saat database baru dibuat (kosong).
  final bool isiDataContoh;

  Database? _db;

  Future<Database> get database async => _db ??= await _buka();

  Future<Database> _buka() async {
    final f = factory ?? databaseFactory;
    final path = namaFile == inMemoryDatabasePath
        ? inMemoryDatabasePath
        : p.join(await f.getDatabasesPath(), namaFile);
    return f.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        // Wajib supaya ON DELETE CASCADE berjalan.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          await buatTabel(db);
          await isiJenisImunisasi(db);
          if (isiDataContoh) await isiDataContohKe(db, DateTime.now());
        },
      ),
    );
  }

  Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }

  static Future<void> buatTabel(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE orang_tua (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_ibu TEXT NOT NULL,
        nama_ayah TEXT NOT NULL DEFAULT '',
        alamat TEXT NOT NULL DEFAULT '',
        no_hp TEXT NOT NULL DEFAULT ''
      )''');
    await db.execute('''
      CREATE TABLE balita (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orang_tua_id INTEGER NOT NULL REFERENCES orang_tua(id) ON DELETE CASCADE,
        nama TEXT NOT NULL,
        jenis_kelamin TEXT NOT NULL CHECK (jenis_kelamin IN ('L','P')),
        tanggal_lahir TEXT NOT NULL
      )''');
    // bulan_kunci (yyyy-MM) + UNIQUE = maksimal satu penimbangan per balita per bulan.
    await db.execute('''
      CREATE TABLE penimbangan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        balita_id INTEGER NOT NULL REFERENCES balita(id) ON DELETE CASCADE,
        tanggal_timbang TEXT NOT NULL,
        berat_gram INTEGER NOT NULL CHECK (berat_gram > 0),
        bulan_kunci TEXT NOT NULL,
        UNIQUE (balita_id, bulan_kunci)
      )''');
    await db.execute('''
      CREATE TABLE jenis_imunisasi (
        id INTEGER PRIMARY KEY,
        nama TEXT NOT NULL,
        usia_jadwal_bulan INTEGER NOT NULL,
        urutan INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE catatan_imunisasi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        balita_id INTEGER NOT NULL REFERENCES balita(id) ON DELETE CASCADE,
        jenis_imunisasi_id INTEGER NOT NULL REFERENCES jenis_imunisasi(id),
        tanggal_diberikan TEXT NOT NULL,
        UNIQUE (balita_id, jenis_imunisasi_id)
      )''');
  }
}
