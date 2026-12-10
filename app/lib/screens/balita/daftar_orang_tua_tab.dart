import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';

/// Tab "Orang Tua": nama ibu/ayah, alamat, nama anak. Ketuk untuk membuka profil.
class DaftarOrangTuaTab extends ConsumerStatefulWidget {
  const DaftarOrangTuaTab({super.key});
  @override
  ConsumerState<DaftarOrangTuaTab> createState() => _DaftarOrangTuaTabState();
}

class _DaftarOrangTuaTabState extends ConsumerState<DaftarOrangTuaTab> {
  String _cari = '';

  /// "Belum ada anak" / "Anak: Rizky Pratama, Nadia Zahra".
  static String _teksAnak(List<String> nama) => nama.isEmpty ? 'Belum ada anak' : 'Anak: ${nama.join(', ')}';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      floatingActionButton: TestId(
        'tombol-tambah-orang-tua',
        child: FloatingActionButton.extended(
          heroTag: 'tambah-ortu',
          onPressed: () => context.push('/form-orang-tua'),
          icon: const Icon(Icons.add, size: 28),
          label: const Text('Tambah orang tua'),
        ),
      ),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final q = _cari.toLowerCase();
          final daftar = d.orangTua
              .where((o) => q.isEmpty || o.namaIbu.toLowerCase().contains(q) || o.namaAyah.toLowerCase().contains(q))
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama ibu atau ayah',
                  prefixIcon: Icon(Icons.search, size: 28),
                ),
                style: const TextStyle(fontSize: 20),
                onChanged: (v) => setState(() => _cari = v.trim()),
              ),
              const SizedBox(height: 14),
              if (daftar.isEmpty) const TeksKosong('Belum ada data orang tua.', ikon: Icons.family_restroom),
              for (final o in daftar) ...[
                TestId(
                  'ortu-${o.namaIbu.toLowerCase().split(' ').first}',
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/orang-tua/${o.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Warna.primerLembut),
                            child: const Icon(Icons.family_restroom, color: Warna.primerGelap, size: 30),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(o.namaIbu, style: Theme.of(context).textTheme.titleMedium),
                              if (o.namaAyah.isNotEmpty)
                                Text('Ayah: ${o.namaAyah}', style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                              if (o.alamat.isNotEmpty)
                                Text(o.alamat, style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                              const SizedBox(height: 4),
                              Text(_teksAnak(d.namaAnak(o.id!)),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Warna.primerGelap)),
                            ]),
                          ),
                          const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}
