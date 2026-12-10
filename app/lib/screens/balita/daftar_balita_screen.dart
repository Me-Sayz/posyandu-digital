import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/data_posyandu.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';
import 'daftar_orang_tua_tab.dart';

enum FilterBalita { semua, rujukan, terlambat }

/// Menu "Balita": tab atas "Balita | Orang Tua".
class DaftarBalitaScreen extends StatelessWidget {
  const DaftarBalitaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Data Balita'),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(56),
            child: ColoredBox(
              color: Colors.white,
              child: TabBar(tabs: [
                Tab(height: 56, child: TestId('tab-balita', child: Text('Balita'))),
                Tab(height: 56, child: TestId('tab-orang-tua', child: Text('Orang Tua'))),
              ]),
            ),
          ),
        ),
        body: const TabBarView(children: [_TabBalita(), DaftarOrangTuaTab()]),
      ),
    );
  }
}

class _TabBalita extends ConsumerStatefulWidget {
  const _TabBalita();
  @override
  ConsumerState<_TabBalita> createState() => _TabBalitaState();
}

class _TabBalitaState extends ConsumerState<_TabBalita> {
  String _cari = '';
  FilterBalita _filter = FilterBalita.semua;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      floatingActionButton: TestId(
        'tombol-tambah-balita',
        child: FloatingActionButton.extended(
          heroTag: 'tambah-balita',
          onPressed: () => context.push('/form-balita'),
          icon: const Icon(Icons.add, size: 28),
          label: const Text('Tambah balita'),
        ),
      ),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final daftar = d.semua.where((i) {
            if (_cari.isNotEmpty && !i.balita.nama.toLowerCase().contains(_cari.toLowerCase())) return false;
            return switch (_filter) {
              FilterBalita.semua => true,
              FilterBalita.rujukan => i.perluRujukan,
              FilterBalita.terlambat => i.adaImunisasiTerlambat,
            };
          }).toList()
            // Yang perlu perhatian tampil paling atas: rujukan, lalu imunisasi terlambat, lalu abjad.
            ..sort((a, b) {
              int prioritas(InfoBalita i) => i.perluRujukan ? 0 : (i.adaImunisasiTerlambat ? 1 : 2);
              final p = prioritas(a).compareTo(prioritas(b));
              return p != 0 ? p : a.balita.nama.toLowerCase().compareTo(b.balita.nama.toLowerCase());
            });
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              TestId(
                'cari-balita',
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama balita',
                    prefixIcon: Icon(Icons.search, size: 28),
                  ),
                  style: const TextStyle(fontSize: 20),
                  onChanged: (v) => setState(() => _cari = v.trim()),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip('filter-semua', 'Semua', FilterBalita.semua),
                _chip('filter-rujukan', 'Perlu Rujukan', FilterBalita.rujukan),
                _chip('filter-terlambat', 'Imunisasi Terlambat', FilterBalita.terlambat),
              ]),
              const SizedBox(height: 14),
              if (daftar.isEmpty)
                TeksKosong(
                  d.semua.isEmpty
                      ? 'Belum ada data balita.\nKetuk "Tambah balita" untuk mulai.'
                      : 'Tidak ada balita yang cocok.',
                  ikon: Icons.child_care,
                )
              else
                for (final info in daftar) ...[
                  ItemBalita(info: info, onTap: () => context.push('/detail/${info.balita.id}')),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String id, String label, FilterBalita f) => TestId(
        id,
        child: ChoiceChip(
          label: Text(label),
          selected: _filter == f,
          onSelected: (_) => setState(() => _filter = f),
        ),
      );
}

/// Satu baris balita: nama, jenis kelamin, usia, nama ibu, badge peringatan.
class ItemBalita extends StatelessWidget {
  const ItemBalita({super.key, required this.info, required this.onTap, this.keterangan, this.badge});
  final InfoBalita info;
  final VoidCallback onTap;

  /// Teks pengganti baris kedua (opsional).
  final String? keterangan;

  /// Badge pengganti (opsional). Jika null, badge peringatan otomatis.
  final List<Widget>? badge;

  @override
  Widget build(BuildContext context) {
    final b = info.balita;
    final daftarBadge = badge ??
        [
          if (info.perluRujukan) StatusBadge.rujukan(),
          if (info.adaImunisasiTerlambat) StatusBadge.imunisasiTerlambat(),
        ];
    return TestId(
      'balita-${b.nama.toLowerCase().split(' ').first}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                AvatarBalita(b),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.nama, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      keterangan ?? '${b.teksJenisKelamin} · ${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}',
                      style: const TextStyle(fontSize: 17, color: Warna.teks2),
                    ),
                    if (daftarBadge.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: daftarBadge),
                    ],
                  ]),
                ),
                const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
