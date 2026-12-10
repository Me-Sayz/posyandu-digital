import 'package:flutter/material.dart';

/// Warna dari design/tokens.css. Semua layar memakai warna dari sini saja.
abstract final class Warna {
  static const primer = Color(0xFF0F766E); // hijau tosca
  static const primerGelap = Color(0xFF115E59);
  static const primerLembut = Color(0xFFCCFBF1);
  static const latar = Color(0xFFF4F7F6);
  static const permukaan = Colors.white;
  static const teks = Color(0xFF102A27);
  static const teks2 = Color(0xFF3F4F4C);
  static const garis = Color(0xFFC9D6D3);

  // Warna status: selalu dipasangkan dengan kata + ikon.
  static const hijau = Color(0xFF15803D); // Naik, Sudah
  static const hijauLembut = Color(0xFFDCFCE7);
  static const oranye = Color(0xFFB45309); // Tidak Naik, Jatuh tempo
  static const oranyeLembut = Color(0xFFFEF3C7);
  static const merah = Color(0xFFB91C1C); // Perlu Rujukan, Terlambat (hanya peringatan)
  static const merahLembut = Color(0xFFFEE2E2);
  static const abu = Color(0xFF475569); // Timbangan Pertama, Belum waktunya
  static const abuLembut = Color(0xFFE2E8F0);
}

/// Ukuran dari tokens.css (dp/sp).
abstract final class Ukuran {
  static const sentuhMin = 56.0; // area sentuh minimum
  static const tombol = 64.0; // tinggi tombol utama
  static const radius = 14.0;
  static const radiusBesar = 20.0;
  static const jarak = 16.0;
}

ThemeData buatTema() {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.primer,
    primary: Warna.primer,
    onPrimary: Colors.white,
    surface: Warna.permukaan,
    onSurface: Warna.teks,
    error: Warna.merah,
  );
  const radius = BorderRadius.all(Radius.circular(Ukuran.radius));
  const teks = TextTheme(
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Warna.teks),
    titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Warna.teks),
    titleMedium: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: Warna.teks),
    bodyLarge: TextStyle(fontSize: 20, color: Warna.teks),
    bodyMedium: TextStyle(fontSize: 18, color: Warna.teks),
    bodySmall: TextStyle(fontSize: 17, color: Warna.teks2),
    labelLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    labelMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.latar,
    textTheme: teks,
    appBarTheme: const AppBarTheme(
      backgroundColor: Warna.primer,
      foregroundColor: Colors.white,
      toolbarHeight: 64,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
      iconTheme: IconThemeData(size: 28, color: Colors.white),
      actionsIconTheme: IconThemeData(size: 28, color: Colors.white),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(Ukuran.sentuhMin, Ukuran.tombol),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(Ukuran.sentuhMin, Ukuran.sentuhMin),
        foregroundColor: Warna.primerGelap,
        side: const BorderSide(color: Warna.primer, width: 2),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(Ukuran.sentuhMin, Ukuran.sentuhMin),
        foregroundColor: Warna.primerGelap,
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(Ukuran.sentuhMin, Ukuran.sentuhMin)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      labelStyle: TextStyle(fontSize: 18, color: Warna.teks2),
      floatingLabelStyle: TextStyle(fontSize: 18, color: Warna.primerGelap),
      hintStyle: TextStyle(fontSize: 18, color: Color(0xFF6B7D79)),
      errorStyle: TextStyle(fontSize: 16, color: Warna.merah),
      helperStyle: TextStyle(fontSize: 16, color: Warna.teks2),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: Warna.garis, width: 2)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: Warna.garis, width: 2)),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: Warna.primer, width: 2.5)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: Colors.white,
      indicatorColor: Warna.primerLembut,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 16,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? Warna.primerGelap : Warna.teks2,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            size: 28,
            color: s.contains(WidgetState.selected) ? Warna.primerGelap : Warna.teks2,
          )),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Warna.primerGelap,
      unselectedLabelColor: Warna.teks2,
      indicatorColor: Warna.primer,
      indicatorSize: TabBarIndicatorSize.tab,
      labelPadding: EdgeInsets.symmetric(horizontal: 4),
      labelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: Warna.garis)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Warna.primer,
      foregroundColor: Colors.white,
      extendedTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      extendedSizeConstraints: BoxConstraints(minHeight: 64, minWidth: 64),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xFF12312D),
      contentTextStyle: TextStyle(fontSize: 18, color: Colors.white),
      closeIconColor: Colors.white,
      showCloseIcon: true,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      titleTextStyle: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: Warna.teks),
      contentTextStyle: TextStyle(fontSize: 18, color: Warna.teks),
    ),
    chipTheme: const ChipThemeData(
      labelStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Warna.teks),
      side: BorderSide(color: Warna.garis, width: 2),
      selectedColor: Warna.primerLembut,
      backgroundColor: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: StadiumBorder(),
    ),
    dividerTheme: const DividerThemeData(color: Warna.garis, thickness: 1),
  );
}
