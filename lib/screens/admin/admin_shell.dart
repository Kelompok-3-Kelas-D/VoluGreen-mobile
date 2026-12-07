import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import '../profile_screen.dart';
import 'activity_moderation_page.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_summary_page.dart';
import 'categories_page.dart';
import 'organizations_page.dart';
import 'reports_page.dart';

/// Kerangka navigasi admin: navigasi bawah dengan 5 tab dan badge jumlah
/// antrean dari `GET admin/summary/`, disegarkan setiap ada keputusan.
/// Kategori jarang diubah, jadi dibuka sebagai halaman dari kartu ringkasan.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _page = AdminPage.summary;
  AdminSummary? _summary;

  /// (halaman, ikon, ikon terpilih, label tab, judul app bar)
  static const _tabs = [
    (AdminPage.summary, Icons.dashboard_outlined, Icons.dashboard, 'Ringkasan', 'Ringkasan'),
    (AdminPage.organizations, Icons.verified_user_outlined, Icons.verified_user, 'Organisasi', 'Verifikasi organisasi'),
    (AdminPage.activities, Icons.fact_check_outlined, Icons.fact_check, 'Moderasi', 'Moderasi kegiatan'),
    (AdminPage.reports, Icons.flag_outlined, Icons.flag, 'Laporan', 'Laporan pengguna'),
    (AdminPage.profile, Icons.person_outline, Icons.person, 'Profil', 'Profil'),
  ];

  @override
  void initState() {
    super.initState();
    _refreshSummary();
  }

  /// Badge bersifat pelengkap: galat jaringan di sini diabaikan karena
  /// setiap halaman sudah menampilkan galatnya sendiri.
  Future<void> _refreshSummary() async {
    try {
      final s = await AdminService.of(context).summary();
      if (mounted) setState(() => _summary = s);
    } catch (_) {}
  }

  int? _badge(int page) => switch (page) {
    AdminPage.organizations => _summary?.organisasiMenunggu,
    AdminPage.activities => _summary?.kegiatanMenunggu,
    AdminPage.reports => _summary?.laporanTerbuka,
    _ => null,
  };

  Widget _withBadge(int page, IconData icon) {
    final n = _badge(page) ?? 0;
    return Badge(isLabelVisible: n > 0, label: Text('$n'), child: Icon(icon));
  }

  Future<void> _open(int page) async {
    if (page == AdminPage.categories) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Kategori kegiatan')),
            body: CategoriesPage(onChanged: _refreshSummary),
          ),
        ),
      );
    } else {
      setState(() => _page = page);
    }
    _refreshSummary();
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tabs.indexWhere((t) => t.$1 == _page);
    return Scaffold(
      appBar: AppBar(title: Text(_tabs[tab].$5)),
      body: switch (_page) {
        AdminPage.summary => AdminSummaryPage(onOpen: _open),
        AdminPage.organizations => OrganizationsPage(onChanged: _refreshSummary),
        AdminPage.activities => ActivityModerationPage(onChanged: _refreshSummary),
        AdminPage.reports => ReportsPage(onChanged: _refreshSummary),
        _ => const ProfileScreen(),
      },
      bottomNavigationBar: AppNavBar(
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => _open(_tabs[i].$1),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(icon: _withBadge(t.$1, t.$2), selectedIcon: _withBadge(t.$1, t.$3), label: t.$4),
          ],
        ),
      ),
    );
  }
}
