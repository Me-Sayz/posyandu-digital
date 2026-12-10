import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/data_posyandu.dart';
import '../../data/repository.dart';
import '../../logic/berat.dart';
import '../../logic/status_timbang.dart';
import '../../logic/usia.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/pilih_tanggal.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Form input penimbangan dengan PRATINJAU STATUS LANGSUNG saat kader mengetik.
class FormPenimbanganScreen extends ConsumerStatefulWidget {
  const FormPenimbanganScreen({super.key, required this.balitaId});
  final int balitaId;

  @override
  ConsumerState<FormPenimbanganScreen> createState() => _FormPenimbanganScreenState();
}

/// Hasil pratinjau sebelum disimpan.
class _Pratinjau {
  _Pratinjau({required this.sebelumnya, required this.status, required this.rujukan});
  final HasilTimbang? sebelumnya;
  final StatusTimbang status;
  final bool rujukan;
}

class _FormPenimbanganScreenState extends ConsumerState<FormPenimbanganScreen> {
  final _berat = TextEditingController();
  DateTime? _tanggal;
  String? _errorBerat;

  @override
  void dispose() {
    _berat.dispose();
    super.dispose();
  }

  /// Timbangan TERAKHIR sebelum tanggal yang dipilih (pembanding "bulan lalu").
  HasilTimbang? _sebelumnya(InfoBalita info, DateTime tanggal) {
    HasilTimbang? hasil;
    for (final r in info.riwayat) {
      if (r.tanggal.isBefore(tanggal) && kunciBulan(r.tanggal) != kunciBulan(tanggal)) hasil = r;
    }
    return hasil;
  }

  /// Timbangan yang sudah ada di bulan yang sama (aturan: satu kali per bulan).
  HasilTimbang? _bentrok(InfoBalita info, DateTime tanggal) {
    for (final r in info.riwayat) {
      if (kunciBulan(r.tanggal) == kunciBulan(tanggal)) return r;
    }
    return null;
  }

  _Pratinjau? _hitungPratinjau(InfoBalita info, DateTime tanggal, int? gram) {
    if (gram == null || gram <= 0) return null;
    final sebelum = _sebelumnya(info, tanggal);
    final status = hitungStatus(beratSebelumnyaGram: sebelum?.beratGram, beratSekarangGram: gram);
    return _Pratinjau(
      sebelumnya: sebelum,
      status: status,
      rujukan: cekRujukan(statusSebelumnya: sebelum?.status, statusSekarang: status),
    );
  }

  Future<void> _simpan(InfoBalita info, DateTime tanggal) async {
    final gram = kgKeGram(_berat.text);
    if (gram == null || gram <= 0) {
      setState(() => _errorBerat = 'Masukkan berat dalam kg, contoh 8,3');
      return;
    }
    if (gram > beratMaksimalWajarGram) {
      final saran = saranBeratGram(gram);
      final pakaiSaran = await konfirmasi(
        context,
        judul: 'Maksudnya ${gramKeKg(saran)} kg?',
        isi: 'Berat ${gramKeKg(gram)} kg terlalu besar untuk balita. Mungkin komanya terlewat.',
        tombolYa: 'Ya, ${gramKeKg(saran)} kg',
        ikon: Icons.help,
      );
      if (pakaiSaran) {
        setState(() => _berat.text = gramKeKg(saran));
      }
      return; // kader melihat pratinjau baru dulu, lalu menekan Simpan lagi
    }
    if (_bentrok(info, tanggal) != null) return;

    final pratinjau = _hitungPratinjau(info, tanggal, gram)!;
    try {
      await ref.read(repositoryProvider).simpanPenimbangan(
            balitaId: info.balita.id!,
            tanggal: tanggal,
            beratGram: gram,
          );
    } on SudahDitimbangException {
      if (mounted) tampilkanPesan(context, 'Balita ini sudah ditimbang di bulan tersebut.', gagal: true);
      return;
    }
    ref.invalidate(dataPosyanduProvider);
    if (!mounted) return;
    tampilkanPesan(
      context,
      'Tersimpan. Status: ${pratinjau.status.label}${pratinjau.rujukan ? '. Perlu Rujukan!' : ''}',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataPosyanduProvider);
    final hariIni = hanyaTanggal(ref.watch(jamProvider)());
    return Scaffold(
      appBar: AppBar(title: const Text('Timbang Balita')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final info = d.info(widget.balitaId);
          if (info == null) return const TeksKosong('Data balita tidak ditemukan.');
          final tanggal = _tanggal ?? hariIni;
          final gram = kgKeGram(_berat.text);
          final pratinjau = _hitungPratinjau(info, tanggal, gram);
          final bentrok = _bentrok(info, tanggal);
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    AvatarBalita(info.balita),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(info.balita.nama, style: Theme.of(context).textTheme.titleMedium),
                        Text('${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}',
                            style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                      ]),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              PilihTanggal(
                id: 'pilih-tanggal-timbang',
                label: 'Tanggal timbang',
                nilai: tanggal,
                awal: info.balita.tanggalLahir, // tidak sebelum lahir
                akhir: hariIni, // tidak di masa depan
                onChanged: (t) => setState(() => _tanggal = t),
              ),
              if (bentrok != null) ...[
                const SizedBox(height: 10),
                TestId(
                  'peringatan-sudah-ditimbang',
                  child: KotakInfo(
                    ikon: Icons.block,
                    warna: Warna.merah,
                    latar: Warna.merahLembut,
                    child: Text('Sudah ditimbang pada ${tanggalPendek(bentrok.tanggal)} '
                        '(${gramKeKg(bentrok.beratGram)} kg). Satu balita hanya boleh ditimbang '
                        'satu kali dalam sebulan. Pilih tanggal di bulan lain.'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text('Berat badan (kg)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              TestId(
                'isian-berat',
                child: TextField(
                  controller: _berat,
                  autofocus: bentrok == null,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, letterSpacing: 1),
                  decoration: InputDecoration(
                    hintText: 'contoh 8,3',
                    hintStyle: const TextStyle(fontSize: 28, color: Color(0xFF94A3A0)),
                    suffixText: 'kg',
                    suffixStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Warna.teks2),
                    errorText: _errorBerat,
                  ),
                  onChanged: (_) => setState(() => _errorBerat = null),
                ),
              ),
              const SizedBox(height: 12),
              if (pratinjau != null) _KotakPratinjau(pratinjau: pratinjau, beratGram: gram!, tanggal: tanggal),
              const SizedBox(height: 16),
              TombolBesar(
                id: 'tombol-simpan-timbang',
                label: 'Simpan',
                ikon: Icons.save,
                onPressed: bentrok != null ? null : () => _simpan(info, tanggal),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _KotakPratinjau extends StatelessWidget {
  const _KotakPratinjau({required this.pratinjau, required this.beratGram, required this.tanggal});
  final _Pratinjau pratinjau;
  final int beratGram;
  final DateTime tanggal;

  @override
  Widget build(BuildContext context) {
    final s = pratinjau.status;
    final sebelum = pratinjau.sebelumnya;
    final nada = switch (s) {
      StatusTimbang.naik => Nada.hijau,
      StatusTimbang.tidakNaik => Nada.oranye,
      StatusTimbang.baru => Nada.abu,
    };
    final ikon = switch (s) {
      StatusTimbang.naik => Icons.trending_up,
      StatusTimbang.tidakNaik => Icons.trending_flat,
      StatusTimbang.baru => Icons.fiber_new,
    };
    String keterangan;
    if (sebelum == null) {
      keterangan = 'Belum ada timbangan sebelumnya';
    } else {
      final selisih = beratGram - sebelum.beratGram;
      final bulanLalu = DateTime(tanggal.year, tanggal.month - 1);
      final pembanding = kunciBulan(sebelum.tanggal) == kunciBulan(bulanLalu)
          ? 'Bulan lalu'
          : 'Timbangan terakhir (${tanggalPendek(sebelum.tanggal)})';
      final arah = selisih > 0
          ? 'naik $selisih gram'
          : selisih < 0
              ? 'turun ${-selisih} gram'
              : 'berat tetap';
      keterangan = '$pembanding ${gramKeKg(sebelum.beratGram)} kg, $arah';
    }
    return Column(children: [
      TestId(
        'pratinjau-status',
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: nada.latar,
            borderRadius: BorderRadius.circular(Ukuran.radius),
            border: Border.all(color: nada.warna, width: 2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(keterangan, style: const TextStyle(fontSize: 18, color: Warna.teks)),
            const SizedBox(height: 4),
            Row(children: [
              Icon(ikon, size: 32, color: nada.warna),
              const SizedBox(width: 8),
              Flexible(
                child: Text(s.labelLengkap,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: nada.warna)),
              ),
            ]),
          ]),
        ),
      ),
      if (pratinjau.rujukan) ...[
        const SizedBox(height: 10),
        const TestId(
          'peringatan-rujukan',
          child: KotakInfo(
            ikon: Icons.local_hospital,
            warna: Warna.merah,
            latar: Warna.merahLembut,
            child: Text.rich(TextSpan(children: [
              TextSpan(text: 'Perlu Rujukan. ', style: TextStyle(fontWeight: FontWeight.w900, color: Warna.merah)),
              TextSpan(text: 'Dua kali berturut-turut Tidak Naik. Sarankan orang tua membawa balita ke puskesmas.'),
            ])),
          ),
        ),
      ],
    ]);
  }
}
