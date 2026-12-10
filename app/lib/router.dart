import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/balita/daftar_balita_screen.dart';
import 'screens/balita/detail_balita_screen.dart';
import 'screens/balita/form_balita_screen.dart';
import 'screens/balita/form_orang_tua_screen.dart';
import 'screens/balita/profil_orang_tua_screen.dart';
import 'screens/dashboard/beranda_screen.dart';
import 'screens/imunisasi/jadwal_imunisasi_screen.dart';
import 'screens/imunisasi/pengingat_imunisasi_screen.dart';
import 'screens/kelola_data/kelola_data_screen.dart';
import 'screens/penimbangan/form_penimbangan_screen.dart';
import 'screens/penimbangan/perlu_rujukan_screen.dart';
import 'screens/penimbangan/timbang_bulan_ini_screen.dart';
import 'widgets/test_id.dart';

/// Daftar semua halaman. 4 menu bawah memakai StatefulShellRoute;
/// halaman lain (detail, form) dibuka di atasnya dengan tombol Kembali.
final router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => KerangkaMenu(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const BerandaScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/balita', builder: (_, _) => const DaftarBalitaScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/timbang', builder: (_, _) => const TimbangBulanIniScreen())]),
        StatefulShellBranch(
            routes: [GoRoute(path: '/imunisasi', builder: (_, _) => const PengingatImunisasiScreen())]),
      ],
    ),
    // /detail/3?tab=1  (tab: 0 Profil, 1 Penimbangan, 2 Imunisasi)
    GoRoute(
      path: '/detail/:id',
      builder: (_, s) => DetailBalitaScreen(
        balitaId: int.parse(s.pathParameters['id']!),
        tabAwal: int.tryParse(s.uri.queryParameters['tab'] ?? '') ?? 0,
      ),
    ),
    // /form-balita (tambah), /form-balita?ortu=2 (tambah anak untuk orang tua 2), /form-balita?id=3 (ubah)
    GoRoute(
      path: '/form-balita',
      builder: (_, s) => FormBalitaScreen(
        balitaId: int.tryParse(s.uri.queryParameters['id'] ?? ''),
        orangTuaAwal: int.tryParse(s.uri.queryParameters['ortu'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/orang-tua/:id',
      builder: (_, s) => ProfilOrangTuaScreen(orangTuaId: int.parse(s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/form-orang-tua',
      builder: (_, s) => FormOrangTuaScreen(orangTuaId: int.tryParse(s.uri.queryParameters['id'] ?? '')),
    ),
    GoRoute(
      path: '/form-timbang/:id',
      builder: (_, s) => FormPenimbanganScreen(balitaId: int.parse(s.pathParameters['id']!)),
    ),
    GoRoute(path: '/rujukan', builder: (_, _) => const PerluRujukanScreen()),
    GoRoute(path: '/jadwal', builder: (_, _) => const JadwalImunisasiScreen()),
    GoRoute(path: '/kelola', builder: (_, _) => const KelolaDataScreen()),
  ],
);

/// Kerangka dengan navigasi bawah 4 menu (ikon + teks).
class KerangkaMenu extends StatelessWidget {
  const KerangkaMenu({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    NavigationDestination menu(String id, IconData ikon, IconData ikonAktif, String label) =>
        NavigationDestination(
          icon: TestId(id, child: Icon(ikon)),
          selectedIcon: TestId(id, child: Icon(ikonAktif)),
          label: label,
        );
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          menu('menu-beranda', Icons.home_outlined, Icons.home, 'Beranda'),
          menu('menu-balita', Icons.child_care_outlined, Icons.child_care, 'Balita'),
          menu('menu-timbang', Icons.monitor_weight_outlined, Icons.monitor_weight, 'Timbang'),
          menu('menu-imunisasi', Icons.vaccines_outlined, Icons.vaccines, 'Imunisasi'),
        ],
      ),
    );
  }
}
