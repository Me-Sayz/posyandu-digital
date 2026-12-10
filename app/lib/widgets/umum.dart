import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../theme.dart';
import 'test_id.dart';

/// Pesan di bawah layar yang tidak cepat hilang (8 detik) dan punya tombol tutup.
void tampilkanPesan(BuildContext context, String teks, {bool gagal = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    duration: const Duration(seconds: 8),
    backgroundColor: gagal ? Warna.merah : null,
    content: TestId(
      'pesan',
      child: Row(children: [
        Icon(gagal ? Icons.error : Icons.check_circle, color: Colors.white, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Text(teks, style: const TextStyle(fontSize: 18, color: Colors.white))),
      ]),
    ),
  ));
}

/// Dialog konfirmasi dengan dua tombol besar. Mengembalikan true jika kader setuju.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  required String tombolYa,
  bool bahaya = false,
  IconData? ikon,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: ikon == null ? null : Icon(ikon, size: 40, color: bahaya ? Warna.merah : Warna.primer),
      title: Text(judul),
      content: SingleChildScrollView(child: Text(isi)),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        TestId(
          'dialog-batal',
          child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        ),
        TestId(
          'dialog-ya',
          child: FilledButton(
            style: bahaya ? FilledButton.styleFrom(backgroundColor: Warna.merah) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tombolYa),
          ),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Lingkaran ikon wajah anak (biru laki-laki, merah muda perempuan).
class AvatarBalita extends StatelessWidget {
  const AvatarBalita(this.balita, {super.key, this.ukuran = 52});
  final Balita balita;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final l = balita.lakiLaki;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: l ? const Color(0xFFDBEAFE) : const Color(0xFFFCE7F3),
      ),
      child: Icon(l ? Icons.face : Icons.face_3,
          size: ukuran * 0.62, color: l ? const Color(0xFF1D4ED8) : const Color(0xFFBE185D)),
    );
  }
}

/// Kotak info/peringatan dengan ikon.
class KotakInfo extends StatelessWidget {
  const KotakInfo({super.key, required this.ikon, required this.child, this.warna = Warna.primer, this.latar = Warna.primerLembut});
  final IconData ikon;
  final Widget child;
  final Color warna;
  final Color latar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(Ukuran.radius),
        border: Border.all(color: warna, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 28),
          const SizedBox(width: 12),
          Expanded(child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 18), child: child)),
        ],
      ),
    );
  }
}

/// Menampilkan isi provider async: memuat / gagal / data.
class TampilanAsync<T> extends StatelessWidget {
  const TampilanAsync({super.key, required this.nilai, required this.builder});
  final AsyncValue<T> nilai;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    // Saat memuat ulang, data lama tetap ditampilkan (tidak berkedip dan tab tidak ter-reset).
    if (nilai.hasValue) return builder(nilai.requireValue);
    if (nilai.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Gagal memuat data: ${nilai.error}', style: const TextStyle(fontSize: 18, color: Warna.merah)),
        ),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Teks kosong yang ramah, misalnya "Belum ada balita".
class TeksKosong extends StatelessWidget {
  const TeksKosong(this.teks, {super.key, this.ikon = Icons.inbox});
  final String teks;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(children: [
        Icon(ikon, size: 56, color: Warna.abu),
        const SizedBox(height: 12),
        Text(teks, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, color: Warna.teks2)),
      ]),
    );
  }
}
