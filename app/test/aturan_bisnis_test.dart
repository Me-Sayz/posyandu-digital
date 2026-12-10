import 'package:flutter_test/flutter_test.dart';
import 'package:posyandu_digital/logic/berat.dart';
import 'package:posyandu_digital/logic/imunisasi_rules.dart';
import 'package:posyandu_digital/logic/status_timbang.dart';
import 'package:posyandu_digital/logic/usia.dart';

/// Membuat riwayat dari daftar berat (gram), satu timbangan per bulan.
List<HasilTimbang> riwayatDari(List<int> beratGram) => hitungRiwayat([
      for (var i = 0; i < beratGram.length; i++)
        DataTimbang(tanggal: DateTime(2026, 1 + i, 10), beratGram: beratGram[i]),
    ]);

void main() {
  group('Status timbang (contoh dari dosen)', () {
    test('1. 8.000 g ke 8.300 g = N (Naik)', () {
      expect(hitungStatus(beratSebelumnyaGram: 8000, beratSekarangGram: 8300), StatusTimbang.naik);
    });

    test('2. 8.000 g ke 8.100 g = T (Tidak Naik)', () {
      expect(hitungStatus(beratSebelumnyaGram: 8000, beratSekarangGram: 8100),
          StatusTimbang.tidakNaik);
    });

    test('3. T bulan lalu lalu T bulan ini = Perlu Rujukan', () {
      expect(
        cekRujukan(statusSebelumnya: StatusTimbang.tidakNaik, statusSekarang: StatusTimbang.tidakNaik),
        isTrue,
      );
      // Versi riwayat: 8.000 (B) -> 8.100 (T) -> 8.150 (T)
      final riwayat = riwayatDari([8000, 8100, 8150]);
      expect(riwayat.map((r) => r.status.kode).join(), 'BTT');
      expect(riwayat.last.perluRujukan, isTrue);
    });
  });

  group('Status timbang (aturan tambahan kelompok)', () {
    test('4. Penimbangan pertama = B (Timbangan Pertama)', () {
      expect(hitungStatus(beratSebelumnyaGram: null, beratSekarangGram: 8000), StatusTimbang.baru);
      expect(riwayatDari([8000]).single.status, StatusTimbang.baru);
    });

    test('5. 8.000 g ke 8.200 g (naik tepat 200 g) = N', () {
      expect(hitungStatus(beratSebelumnyaGram: 8000, beratSekarangGram: 8200), StatusTimbang.naik);
    });

    test('6. 8.000 g ke 7.900 g (turun) = T', () {
      expect(hitungStatus(beratSebelumnyaGram: 8000, beratSekarangGram: 7900),
          StatusTimbang.tidakNaik);
    });

    test('7. B lalu T = bukan rujukan', () {
      final riwayat = riwayatDari([8000, 8050]); // B, T
      expect(riwayat.map((r) => r.status.kode).join(), 'BT');
      expect(riwayat.last.perluRujukan, isFalse);
      expect(balitaPerluRujukan(riwayat), isFalse);
    });

    test('8. T, N, T = bukan rujukan', () {
      final riwayat = riwayatDari([8000, 8000, 8300, 8300]); // B, T, N, T
      expect(riwayat.map((r) => r.status.kode).join(), 'BTNT');
      expect(riwayat.last.perluRujukan, isFalse);
    });

    test('9. T, T, T = rujukan di T ke-2 dan ke-3', () {
      final riwayat = riwayatDari([8000, 8000, 8000, 8000]); // B, T, T, T
      expect(riwayat.map((r) => r.status.kode).join(), 'BTTT');
      expect(riwayat.map((r) => r.perluRujukan).toList(), [false, false, true, true]);
      expect(balitaPerluRujukan(riwayat), isTrue);
    });

    test('Pembanding adalah timbangan TERAKHIR walaupun bolos satu bulan', () {
      final riwayat = hitungRiwayat([
        DataTimbang(tanggal: DateTime(2026, 1, 10), beratGram: 8000),
        DataTimbang(tanggal: DateTime(2026, 3, 10), beratGram: 8300), // Februari bolos
      ]);
      expect(riwayat.last.status, StatusTimbang.naik);
      expect(riwayat.last.selisihGram, 300);
    });

    test('Status dihitung ulang dari riwayat walau data dimasukkan tidak berurutan', () {
      final riwayat = hitungRiwayat([
        DataTimbang(tanggal: DateTime(2026, 3, 10), beratGram: 8300),
        DataTimbang(tanggal: DateTime(2026, 1, 10), beratGram: 8000),
      ]);
      expect(riwayat.map((r) => r.status.kode).join(), 'BN');
    });
  });

  group('Usia dalam bulan penuh', () {
    test('10. Lahir 15 Mar 2026: 8 bulan pada 14 Des 2026, 9 bulan pada 15 Des 2026', () {
      final lahir = DateTime(2026, 3, 15);
      expect(hitungUsiaBulan(tanggalLahir: lahir, hariIni: DateTime(2026, 12, 14)), 8);
      expect(hitungUsiaBulan(tanggalLahir: lahir, hariIni: DateTime(2026, 12, 15)), 9);
    });

    test('Bayi baru lahir berusia 0 bulan', () {
      expect(hitungUsiaBulan(tanggalLahir: DateTime(2026, 12, 4), hariIni: DateTime(2026, 12, 11)), 0);
    });
  });

  group('Status imunisasi', () {
    test('11. Jadwal 2 bln, usia 3 bln, belum dicatat = Terlambat', () {
      expect(statusImunisasi(usiaBulan: 3, usiaJadwalBulan: 2, sudahDicatat: false),
          StatusImunisasi.terlambat);
      expect(bulanLewatJadwal(usiaBulan: 3, usiaJadwalBulan: 2), 1);
    });

    test('12. Jadwal 2 bln, usia 3 bln, sudah dicatat = Sudah', () {
      expect(statusImunisasi(usiaBulan: 3, usiaJadwalBulan: 2, sudahDicatat: true),
          StatusImunisasi.sudah);
    });

    test('13. Jadwal 2 bln: usia 2 bln = Jatuh tempo, usia 1 bln = Belum waktunya', () {
      expect(statusImunisasi(usiaBulan: 2, usiaJadwalBulan: 2, sudahDicatat: false),
          StatusImunisasi.jatuhTempo);
      expect(statusImunisasi(usiaBulan: 1, usiaJadwalBulan: 2, sudahDicatat: false),
          StatusImunisasi.belumWaktunya);
    });

    test('Batas terlambat adalah konstanta 1 bulan', () {
      expect(batasTerlambatBulan, 1);
    });
  });

  group('Konversi berat', () {
    test('14. "8,3" kg = 8300 gram', () {
      expect(kgKeGram('8,3'), 8300);
    });

    test('Format lain yang diterima: "8.3", "8", "10,15"', () {
      expect(kgKeGram('8.3'), 8300);
      expect(kgKeGram('8'), 8000);
      expect(kgKeGram('10,15'), 10150);
      expect(kgKeGram(''), isNull);
      expect(kgKeGram('abc'), isNull);
    });

    test('Gram ditampilkan kembali sebagai kg dengan koma', () {
      expect(gramKeKg(8000), '8,0');
      expect(gramKeKg(8300), '8,3');
      expect(gramKeKg(7950), '7,95');
    });

    test('Berat 83 kg disarankan menjadi 8,3 kg', () {
      expect(saranBeratGram(83000), 8300);
    });
  });
}
