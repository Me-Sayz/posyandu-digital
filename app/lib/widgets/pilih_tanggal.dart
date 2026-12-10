import 'package:flutter/material.dart';

import '../theme.dart';
import 'format.dart';
import 'test_id.dart';

/// Kolom tanggal yang membuka kalender saat diketuk (tanpa mengetik).
class PilihTanggal extends StatelessWidget {
  const PilihTanggal({
    super.key,
    required this.id,
    required this.label,
    required this.nilai,
    required this.awal,
    required this.akhir,
    required this.onChanged,
    this.errorText,
    this.helperText,
  });

  final String id;
  final String label;
  final DateTime? nilai;

  /// Tanggal paling awal yang boleh dipilih (misalnya tanggal lahir).
  final DateTime awal;

  /// Tanggal paling akhir (hari ini: tidak boleh masa depan).
  final DateTime akhir;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return TestId(
      id,
      child: InkWell(
        borderRadius: BorderRadius.circular(Ukuran.radius),
        onTap: () async {
          final awalAman = awal.isAfter(akhir) ? akhir : awal;
          var awalPilih = nilai ?? akhir;
          if (awalPilih.isBefore(awalAman)) awalPilih = awalAman;
          if (awalPilih.isAfter(akhir)) awalPilih = akhir;
          final hasil = await showDatePicker(
            context: context,
            initialDate: awalPilih,
            firstDate: awalAman,
            lastDate: akhir,
            helpText: label,
            cancelText: 'Batal',
            confirmText: 'Pilih',
          );
          if (hasil != null) onChanged(hasil);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            helperText: helperText,
            suffixIcon: const Icon(Icons.calendar_month, size: 28),
          ),
          child: Text(
            nilai == null ? 'Ketuk untuk memilih' : tanggalPanjang(nilai!),
            style: TextStyle(fontSize: 20, color: nilai == null ? Warna.teks2 : Warna.teks),
          ),
        ),
      ),
    );
  }
}
