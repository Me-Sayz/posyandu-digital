import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../logic/usia.dart';
import '../../models/models.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/pilih_tanggal.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Tambah (balitaId null) atau ubah data balita.
class FormBalitaScreen extends ConsumerStatefulWidget {
  const FormBalitaScreen({super.key, this.balitaId, this.orangTuaAwal});
  final int? balitaId;

  /// Orang tua yang langsung terpilih saat menambah anak dari Profil Orang Tua.
  final int? orangTuaAwal;

  @override
  ConsumerState<FormBalitaScreen> createState() => _FormBalitaScreenState();
}

class _FormBalitaScreenState extends ConsumerState<FormBalitaScreen> {
  static const _tambahOrangTuaBaru = -1;
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  late int? _orangTuaId = widget.orangTuaAwal;
  String? _jk;
  DateTime? _lahir;
  bool _sudahCoba = false;
  bool get _ubah => widget.balitaId != null;

  @override
  void initState() {
    super.initState();
    final b = ref.read(dataPosyanduProvider).value?.info(widget.balitaId ?? -1)?.balita;
    if (b != null) {
      _nama.text = b.nama;
      _orangTuaId = b.orangTuaId;
      _jk = b.jenisKelamin;
      _lahir = b.tanggalLahir;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _pilihOrangTua(int? id) async {
    if (id != _tambahOrangTuaBaru) return setState(() => _orangTuaId = id);
    // Buka form orang tua; setelah disimpan, otomatis terpilih.
    final idBaru = await context.push<int>('/form-orang-tua');
    if (idBaru != null && mounted) setState(() => _orangTuaId = idBaru);
  }

  Future<void> _simpan() async {
    setState(() => _sudahCoba = true);
    final formOk = _form.currentState!.validate();
    if (!formOk || _jk == null || _lahir == null || _orangTuaId == null) return;
    final id = await ref.read(repositoryProvider).simpanBalita(Balita(
          id: widget.balitaId,
          orangTuaId: _orangTuaId!,
          nama: _nama.text.trim(),
          jenisKelamin: _jk!,
          tanggalLahir: _lahir!,
        ));
    ref.invalidate(dataPosyanduProvider);
    if (!mounted) return;
    tampilkanPesan(context, 'Data ${_nama.text.trim()} tersimpan.');
    if (_ubah) {
      context.pop();
    } else {
      context.pushReplacement('/detail/$id');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dataPosyanduProvider).value;
    final hariIni = hanyaTanggal(ref.watch(jamProvider)());
    final ortu = data?.orangTua ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(_ubah ? 'Ubah Balita' : 'Tambah Balita')),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TestId(
                'pilih-orang-tua',
                child: DropdownButtonFormField<int>(
                  initialValue: ortu.any((o) => o.id == _orangTuaId) ? _orangTuaId : null,
                  key: ValueKey('ortu-$_orangTuaId-${ortu.length}'),
                  isExpanded: true,
                  itemHeight: 64,
                  decoration: const InputDecoration(labelText: 'Orang tua'),
                  style: const TextStyle(fontSize: 20, color: Warna.teks),
                  items: [
                    for (final o in ortu)
                      DropdownMenuItem(value: o.id, child: Text(o.namaLengkap, overflow: TextOverflow.ellipsis)),
                    const DropdownMenuItem(
                      value: _tambahOrangTuaBaru,
                      child: TestId('opsi-tambah-orang-tua', child: Row(children: [
                        Icon(Icons.person_add, color: Warna.primerGelap),
                        SizedBox(width: 8),
                        Text('Tambah orang tua baru',
                            style: TextStyle(color: Warna.primerGelap, fontWeight: FontWeight.w700)),
                      ])),
                    ),
                  ],
                  validator: (v) => (v == null || v == _tambahOrangTuaBaru) ? 'Pilih orang tua' : null,
                  onChanged: _pilihOrangTua,
                ),
              ),
              const SizedBox(height: 16),
              TestId('isian-nama-balita', child: TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama balita'),
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              )),
              const SizedBox(height: 16),
              const Text('Jenis kelamin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _tombolJk('L', 'Laki-laki', Icons.face, 'pilih-laki-laki')),
                const SizedBox(width: 12),
                Expanded(child: _tombolJk('P', 'Perempuan', Icons.face_3, 'pilih-perempuan')),
              ]),
              if (_sudahCoba && _jk == null)
                const Padding(
                  padding: EdgeInsets.only(top: 6, left: 12),
                  child: Text('Pilih jenis kelamin', style: TextStyle(fontSize: 16, color: Warna.merah)),
                ),
              const SizedBox(height: 16),
              PilihTanggal(
                id: 'pilih-tanggal-lahir',
                label: 'Tanggal lahir',
                nilai: _lahir,
                awal: DateTime(hariIni.year - 6),
                akhir: hariIni, // tidak boleh masa depan
                onChanged: (t) => setState(() => _lahir = t),
                errorText: _sudahCoba && _lahir == null ? 'Pilih tanggal lahir' : null,
                helperText: _lahir == null
                    ? null
                    : 'Usia sekarang: ${hitungUsiaBulan(tanggalLahir: _lahir!, hariIni: hariIni)} bulan',
              ),
              const SizedBox(height: 28),
              TombolBesar(id: 'tombol-simpan-balita', label: 'Simpan', ikon: Icons.save, onPressed: _simpan),
            ],
          ),
        ),
      ),
    );
  }

  /// Tombol pilihan besar (bukan dropdown) untuk jenis kelamin.
  Widget _tombolJk(String kode, String label, IconData ikon, String id) {
    final dipilih = _jk == kode;
    return TestId(
      id,
      child: Material(
        color: dipilih ? Warna.primerLembut : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Ukuran.radius),
          side: BorderSide(color: dipilih ? Warna.primer : Warna.garis, width: dipilih ? 3 : 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Ukuran.radius),
          onTap: () => setState(() => _jk = kode),
          child: SizedBox(
            height: 72,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(dipilih ? Icons.check_circle : ikon, color: dipilih ? Warna.primerGelap : Warna.teks2, size: 28),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: dipilih ? Warna.primerGelap : Warna.teks)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
