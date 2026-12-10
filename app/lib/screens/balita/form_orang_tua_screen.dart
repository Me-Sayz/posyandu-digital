import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Tambah (orangTuaId null) atau ubah data orang tua.
/// Saat disimpan, halaman ditutup dan mengembalikan id orang tua.
class FormOrangTuaScreen extends ConsumerStatefulWidget {
  const FormOrangTuaScreen({super.key, this.orangTuaId});
  final int? orangTuaId;

  @override
  ConsumerState<FormOrangTuaScreen> createState() => _FormOrangTuaScreenState();
}

class _FormOrangTuaScreenState extends ConsumerState<FormOrangTuaScreen> {
  final _form = GlobalKey<FormState>();
  final _ibu = TextEditingController();
  final _ayah = TextEditingController();
  final _alamat = TextEditingController();
  final _hp = TextEditingController();
  bool get _ubah => widget.orangTuaId != null;

  @override
  void initState() {
    super.initState();
    final o = ref.read(dataPosyanduProvider).value?.orangTuaById(widget.orangTuaId ?? -1);
    if (o != null) {
      _ibu.text = o.namaIbu;
      _ayah.text = o.namaAyah;
      _alamat.text = o.alamat;
      _hp.text = o.noHp;
    }
  }

  @override
  void dispose() {
    for (final c in [_ibu, _ayah, _alamat, _hp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final id = await ref.read(repositoryProvider).simpanOrangTua(OrangTua(
          id: widget.orangTuaId,
          namaIbu: _ibu.text.trim(),
          namaAyah: _ayah.text.trim(),
          alamat: _alamat.text.trim(),
          noHp: _hp.text.trim(),
        ));
    ref.invalidate(dataPosyanduProvider);
    if (!mounted) return;
    tampilkanPesan(context, 'Data orang tua tersimpan.');
    context.pop(id);
  }

  Future<void> _hapus() async {
    final d = ref.read(dataPosyanduProvider).value;
    final anak = d?.balita.where((b) => b.orangTuaId == widget.orangTuaId).map((b) => b.nama).toList() ?? [];
    final ok = await konfirmasi(
      context,
      judul: 'Hapus orang tua?',
      isi: anak.isEmpty
          ? 'Data ${_ibu.text} akan dihapus.'
          : 'Data ${_ibu.text} akan dihapus BESERTA ${anak.length} anak (${anak.join(', ')}), '
              'semua hasil timbang, dan catatan imunisasinya. Data yang dihapus tidak bisa dikembalikan.',
      tombolYa: 'Ya, hapus',
      bahaya: true,
      ikon: Icons.delete_forever,
    );
    if (!ok) return;
    await ref.read(repositoryProvider).hapusOrangTua(widget.orangTuaId!);
    ref.invalidate(dataPosyanduProvider);
    if (!mounted) return;
    tampilkanPesan(context, 'Data orang tua dihapus.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    String? wajib(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;
    return Scaffold(
      appBar: AppBar(title: Text(_ubah ? 'Ubah Orang Tua' : 'Tambah Orang Tua')),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TestId('isian-nama-ibu', child: TextFormField(
                controller: _ibu,
                decoration: const InputDecoration(labelText: 'Nama ibu'),
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: wajib,
              )),
              const SizedBox(height: 14),
              TestId('isian-nama-ayah', child: TextFormField(
                controller: _ayah,
                decoration: const InputDecoration(labelText: 'Nama ayah'),
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
              )),
              const SizedBox(height: 14),
              TestId('isian-alamat', child: TextFormField(
                controller: _alamat,
                decoration: const InputDecoration(labelText: 'Alamat'),
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
              )),
              const SizedBox(height: 14),
              TestId('isian-no-hp', child: TextFormField(
                controller: _hp,
                decoration: const InputDecoration(labelText: 'Nomor HP', prefixIcon: Icon(Icons.call)),
                style: const TextStyle(fontSize: 20),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
                textInputAction: TextInputAction.done,
              )),
              const SizedBox(height: 24),
              TombolBesar(id: 'tombol-simpan-orang-tua', label: 'Simpan', ikon: Icons.save, onPressed: _simpan),
              if (_ubah) ...[
                const SizedBox(height: 12),
                TombolBesar(
                  id: 'tombol-hapus-orang-tua',
                  label: 'Hapus orang tua',
                  ikon: Icons.delete,
                  gaya: GayaTombol.bahaya,
                  onPressed: _hapus,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
