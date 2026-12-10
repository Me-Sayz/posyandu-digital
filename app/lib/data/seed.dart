import 'package:sqflite/sqflite.dart';

import '../logic/usia.dart';
import '../models/models.dart';

/// Master vaksin (data contoh sederhana untuk tugas, bukan jadwal resmi).
const daftarJenisImunisasi = <(int id, String nama, int usiaJadwal)>[
  (1, 'HB-0', 0),
  (2, 'BCG', 1),
  (3, 'Polio 1', 1),
  (4, 'DPT-HB-Hib 1', 2),
  (5, 'Polio 2', 2),
  (6, 'DPT-HB-Hib 2', 3),
  (7, 'Polio 3', 3),
  (8, 'DPT-HB-Hib 3', 4),
  (9, 'Polio 4', 4),
  (10, 'IPV', 4),
  (11, 'Campak/MR', 9),
];

Future<void> isiJenisImunisasi(DatabaseExecutor db) async {
  for (var i = 0; i < daftarJenisImunisasi.length; i++) {
    final (id, nama, usia) = daftarJenisImunisasi[i];
    await db.insert(
      'jenis_imunisasi',
      {'id': id, 'nama': nama, 'usia_jadwal_bulan': usia, 'urutan': i + 1},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

/// Mengisi data contoh dengan tanggal RELATIF terhadap [hariIni],
/// supaya demo selalu valid kapan pun aplikasi dijalankan.
///
/// | Balita  | Kondisi                                                       |
/// |---------|---------------------------------------------------------------|
/// | Rizky   | B, N, T, T -> Perlu Rujukan                                   |
/// | Aisyah  | B, N, N -> sehat, imunisasi lengkap sesuai usia               |
/// | Bima    | ditimbang bulan ini, beberapa imunisasi terlambat             |
/// | Nadia   | kakak Rizky (orang tua dua anak), belum ditimbang bulan ini   |
/// | Kenzo   | B, N, T (bulan lalu), belum ditimbang bulan ini               |
/// | Alya    | bayi baru lahir (< 1 bulan), HB-0 jatuh tempo                 |
Future<void> isiDataContohKe(DatabaseExecutor db, DateTime hariIni) async {
  final h = hanyaTanggal(hariIni);
  // Tanggal lahir: tanggal 1, "n" bulan yang lalu -> usia tepat n bulan.
  DateTime lahirBulanLalu(int n) => DateTime(h.year, h.month - n, 1);
  // Tanggal timbang: tanggal 10 bulan lalu, atau paling lambat hari ini untuk bulan ini.
  DateTime timbangBulanLalu(int n) =>
      n == 0 ? DateTime(h.year, h.month, h.day < 5 ? h.day : 5) : DateTime(h.year, h.month - n, 10);

  Future<int> ortu(String ibu, String ayah, String alamat, String hp) => db.insert('orang_tua',
      OrangTua(namaIbu: ibu, namaAyah: ayah, alamat: alamat, noHp: hp).toMap());

  Future<int> anak(int ortuId, String nama, String jk, DateTime lahir) => db.insert('balita',
      Balita(orangTuaId: ortuId, nama: nama, jenisKelamin: jk, tanggalLahir: lahir).toMap());

  Future<void> timbang(int balitaId, int bulanLalu, int gram) {
    final t = timbangBulanLalu(bulanLalu);
    return db.insert('penimbangan', {
      'balita_id': balitaId,
      'tanggal_timbang': tanggalKeTeks(t),
      'berat_gram': gram,
      'bulan_kunci': kunciBulan(t),
    });
  }

  // Catat vaksin yang jadwalnya <= batasUsia, diberikan pada tanggal 2 bulan jadwal.
  Future<void> imunisasiSampai(int balitaId, DateTime lahir, int batasUsia) async {
    for (final (id, _, usia) in daftarJenisImunisasi) {
      if (usia > batasUsia) continue;
      final tgl = DateTime(lahir.year, lahir.month + usia, 2);
      await db.insert('catatan_imunisasi', {
        'balita_id': balitaId,
        'jenis_imunisasi_id': id,
        'tanggal_diberikan': tanggalKeTeks(tgl.isAfter(h) ? h : tgl),
      });
    }
  }

  // 1. Siti Aminah: dua anak (Rizky & Nadia)
  final siti = await ortu('Siti Aminah', 'Ahmad Fauzi', 'Jl. Melati No. 5, RT 02', '081234567801');
  final lahirRizky = lahirBulanLalu(10);
  final rizky = await anak(siti, 'Rizky Pratama', 'L', lahirRizky);
  await timbang(rizky, 3, 7600); // B
  await timbang(rizky, 2, 7900); // N (+300)
  await timbang(rizky, 1, 7950); // T (+50)
  await timbang(rizky, 0, 7900); // T (-50) -> Perlu Rujukan
  await imunisasiSampai(rizky, lahirRizky, 9);

  final lahirNadia = lahirBulanLalu(15);
  final nadia = await anak(siti, 'Nadia Zahra', 'P', lahirNadia);
  await timbang(nadia, 3, 9200); // B
  await timbang(nadia, 2, 9500); // N
  await timbang(nadia, 1, 9800); // N, belum ditimbang bulan ini
  await imunisasiSampai(nadia, lahirNadia, 9);

  // 2. Dewi Lestari: Aisyah sehat
  final dewi = await ortu('Dewi Lestari', 'Budi Santoso', 'Jl. Kenanga No. 12, RT 01', '081298765402');
  final lahirAisyah = lahirBulanLalu(7);
  final aisyah = await anak(dewi, 'Aisyah Putri', 'P', lahirAisyah);
  await timbang(aisyah, 2, 6800); // B
  await timbang(aisyah, 1, 7100); // N
  await timbang(aisyah, 0, 7400); // N
  await imunisasiSampai(aisyah, lahirAisyah, 7);

  // 3. Rina Wati: Bima, imunisasi terlambat (hanya HB-0)
  final rina = await ortu('Rina Wati', 'Joko Saputra', 'Gg. Mawar No. 3, RT 03', '085712340003');
  final lahirBima = lahirBulanLalu(6);
  final bima = await anak(rina, 'Bima Saputra', 'L', lahirBima);
  await timbang(bima, 1, 6900); // B
  await timbang(bima, 0, 7200); // N
  await imunisasiSampai(bima, lahirBima, 0);

  // 4. Maya Sari: Kenzo, T bulan lalu, belum ditimbang bulan ini
  final maya = await ortu('Maya Sari', 'Rudi Wijaya', 'Jl. Anggrek No. 8, RT 04', '087812340004');
  final lahirKenzo = lahirBulanLalu(4);
  final kenzo = await anak(maya, 'Kenzo Wijaya', 'L', lahirKenzo);
  await timbang(kenzo, 3, 4200); // B
  await timbang(kenzo, 2, 5000); // N
  await timbang(kenzo, 1, 5100); // T
  await imunisasiSampai(kenzo, lahirKenzo, 3); // vaksin bulan ke-4 jatuh tempo

  // 5. Nur Hidayah: Alya bayi baru lahir (7 hari)
  final nur = await ortu('Nur Hidayah', 'Andi Ramadhan', 'Jl. Dahlia No. 1, RT 02', '081377770005');
  await anak(nur, 'Alya Ramadhani', 'P', h.subtract(const Duration(days: 7)));
}
