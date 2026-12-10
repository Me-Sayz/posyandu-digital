import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/data_posyandu.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';

/// Menu "Imunisasi": vaksin yang TERLAMBAT dan yang SUDAH WAKTUNYA (jatuh tempo),
/// dikelompokkan per balita. Ketuk kartu untuk mencatat di Detail Balita.
class PengingatImunisasiScreen extends ConsumerWidget {
  const PengingatImunisasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Imunisasi'),
        actions: [
          TestId(
            'tombol-jadwal',
            child: IconButton(
              tooltip: 'Jadwal imunisasi',
              icon: const Icon(Icons.calendar_month),
              onPressed: () => context.push('/jadwal'),
            ),
          ),
        ],
      ),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final terlambat = d.imunisasiTerlambat;
          final jatuhTempo = d.imunisasiJatuhTempo;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
            const KotakInfo(
              ikon: Icons.info,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Sudah waktunya', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ': usia anak sudah masuk jadwal vaksin. '),
                TextSpan(text: 'Terlambat', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ': sudah lewat 1 bulan dari jadwal. Ketuk nama balita untuk mencatat.'),
              ])),
            ),
            if (terlambat.isEmpty && jatuhTempo.isEmpty)
              const TestId(
                'pengingat-kosong',
                child: TeksKosong('Tidak ada imunisasi yang perlu diberikan saat ini.', ikon: Icons.verified),
              ),
            if (terlambat.isNotEmpty) ...[
              _JudulBagian(
                id: 'bagian-terlambat',
                judul: 'Terlambat',
                jumlah: terlambat.length,
                nada: Nada.merah,
                ikon: Icons.warning_rounded,
              ),
              for (final info in terlambat)
                _KartuPengingat(
                  id: 'pengingat-${_namaDepan(info)}',
                  info: info,
                  vaksin: info.vaksinTerlambat,
                  nada: Nada.merah,
                  ikon: Icons.warning_rounded,
                  keterangan: (v) => ', terlambat ${v.bulanLewat} bulan',
                ),
            ],
            if (jatuhTempo.isNotEmpty) ...[
              _JudulBagian(
                id: 'bagian-jatuh-tempo',
                judul: 'Sudah waktunya',
                jumlah: jatuhTempo.length,
                nada: Nada.oranye,
                ikon: Icons.notifications_active,
              ),
              for (final info in jatuhTempo)
                _KartuPengingat(
                  id: 'tempo-${_namaDepan(info)}',
                  info: info,
                  vaksin: info.vaksinJatuhTempo,
                  nada: Nada.oranye,
                  ikon: Icons.notifications_active,
                  keterangan: (v) => ', jadwal usia ${v.jenis.usiaJadwalBulan} bulan',
                ),
            ],
          ]);
        },
      ),
    );
  }

  static String _namaDepan(InfoBalita i) => i.balita.nama.toLowerCase().split(' ').first;
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian({required this.id, required this.judul, required this.jumlah, required this.nada, required this.ikon});
  final String id;
  final String judul;
  final int jumlah;
  final Nada nada;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: TestId(
        id,
        child: Row(children: [
          Icon(ikon, color: nada.warna, size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Text('$judul · $jumlah balita',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: nada.warna)),
          ),
        ]),
      ),
    );
  }
}

class _KartuPengingat extends StatelessWidget {
  const _KartuPengingat({
    required this.id,
    required this.info,
    required this.vaksin,
    required this.nada,
    required this.ikon,
    required this.keterangan,
  });
  final String id;
  final InfoBalita info;
  final List<VaksinBalita> vaksin;
  final Nada nada;
  final IconData ikon;
  final String Function(VaksinBalita v) keterangan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TestId(
        id,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Ukuran.radiusBesar),
            side: BorderSide(color: nada.warna, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/detail/${info.balita.id}?tab=2'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  AvatarBalita(info.balita),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(info.balita.nama, style: Theme.of(context).textTheme.titleMedium),
                      Text('${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}',
                          style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
                ]),
                const SizedBox(height: 6),
                for (final v in vaksin)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      Icon(ikon, color: nada.warna, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(TextSpan(style: const TextStyle(fontSize: 18), children: [
                          TextSpan(text: v.jenis.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: keterangan(v)),
                        ])),
                      ),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
