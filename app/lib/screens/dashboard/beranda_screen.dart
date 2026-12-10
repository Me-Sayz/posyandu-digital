import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/kartu_ringkasan.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Beranda: ringkasan hari ini dalam 3 kartu besar + tombol "Mulai penimbangan".
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  String _salam(DateTime t) => switch (t.hour) {
        < 11 => 'Selamat pagi',
        < 15 => 'Selamat siang',
        < 18 => 'Selamat sore',
        _ => 'Selamat malam',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    final sekarang = ref.watch(jamProvider)();
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.health_and_safety, size: 30),
        titleSpacing: 0,
        title: const Text('Posyandu Digital'),
        actions: [
          TestId(
            'tombol-kelola-data',
            child: IconButton(
              tooltip: 'Kelola Data',
              icon: const Icon(Icons.settings),
              onPressed: () => context.push('/kelola'),
            ),
          ),
        ],
      ),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final total = d.semua.length;
          final ditimbang = d.jumlahDitimbangBulanIni;
          return ListView(
            padding: const EdgeInsets.all(Ukuran.jarak),
            children: [
              Text(tanggalPanjang(sekarang), style: const TextStyle(fontSize: 20, color: Warna.teks2)),
              const SizedBox(height: 4),
              Text('${_salam(sekarang)}, Kader!', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              KartuRingkasan(
                id: 'kartu-rujukan',
                ikon: Icons.local_hospital,
                label: 'Perlu rujukan',
                nilai: '${d.perluRujukan.length} balita',
                nada: Nada.merah,
                onTap: () => context.push('/rujukan'),
              ),
              const SizedBox(height: 12),
              KartuRingkasan(
                id: 'kartu-imunisasi',
                ikon: Icons.vaccines,
                label: 'Imunisasi terlambat',
                nilai: '${d.imunisasiTerlambat.length} balita',
                nada: Nada.oranye,
                onTap: () => context.go('/imunisasi'),
              ),
              const SizedBox(height: 12),
              KartuRingkasan(
                id: 'kartu-ditimbang',
                ikon: Icons.monitor_weight,
                label: 'Ditimbang bulan ini',
                nilai: '$ditimbang dari $total',
                nada: Nada.abu,
                tebal: false,
                progres: total == 0 ? 0 : ditimbang / total,
                onTap: () => context.go('/timbang'),
              ),
              const SizedBox(height: 24),
              TombolBesar(
                id: 'tombol-mulai-timbang',
                label: 'Mulai penimbangan',
                ikon: Icons.scale,
                onPressed: () => context.go('/timbang'),
              ),
            ],
          );
        },
      ),
    );
  }
}
