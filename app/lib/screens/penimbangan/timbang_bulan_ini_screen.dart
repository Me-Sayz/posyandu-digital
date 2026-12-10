import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../logic/berat.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/umum.dart';
import '../balita/daftar_balita_screen.dart';

/// Menu "Timbang": semua balita dengan tanda Sudah/Belum ditimbang bulan ini.
class TimbangBulanIniScreen extends ConsumerWidget {
  const TimbangBulanIniScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    final hariIni = ref.watch(jamProvider)();
    return Scaffold(
      appBar: AppBar(title: Text('Timbang ${bulanTahun(hariIni)}')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final semua = d.semua;
          final belum = semua.where((i) => !i.sudahDitimbangBulanIni).toList();
          final sudah = semua.where((i) => i.sudahDitimbangBulanIni).toList();
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(style: const TextStyle(fontSize: 20), children: [
                    TextSpan(text: '${sudah.length} dari ${semua.length}', style: const TextStyle(fontWeight: FontWeight.w900)),
                    const TextSpan(text: ' balita sudah ditimbang'),
                  ])),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: semua.isEmpty ? 0 : sudah.length / semua.length,
                      minHeight: 12,
                      backgroundColor: Warna.abuLembut,
                      color: Warna.primer,
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Text('Belum ditimbang (${belum.length})', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (belum.isEmpty) const TeksKosong('Semua balita sudah ditimbang bulan ini. Hebat!', ikon: Icons.celebration),
            for (final info in belum) ...[
              ItemBalita(
                info: info,
                keterangan: '${info.usiaBulan} bulan · '
                    '${info.timbanganTerakhir == null ? 'belum pernah ditimbang' : 'terakhir ${gramKeKg(info.timbanganTerakhir!.beratGram)} kg'}',
                badge: const [StatusBadge(label: 'Belum', ikon: Icons.radio_button_unchecked, nada: Nada.abu)],
                onTap: () => context.push('/form-timbang/${info.balita.id}'),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            Text('Sudah ditimbang (${sudah.length})', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final info in sudah) ...[
              ItemBalita(
                info: info,
                keterangan: '${info.usiaBulan} bulan · ${gramKeKg(info.timbanganBulanIni!.beratGram)} kg',
                badge: [
                  StatusBadge(
                      label: 'Sudah · ${info.timbanganBulanIni!.status.label}',
                      ikon: Icons.check_circle,
                      nada: Nada.hijau),
                  if (info.timbanganBulanIni!.perluRujukan) StatusBadge.rujukan(),
                ],
                onTap: () => context.push('/detail/${info.balita.id}?tab=1'),
              ),
              const SizedBox(height: 10),
            ],
          ]);
        },
      ),
    );
  }
}
