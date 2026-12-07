import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth_provider.dart';
import '../../widgets/common.dart';
import '../profile_screen.dart';
import 'activity_moderation_page.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_summary_page.dart';
import 'categories_page.dart';
import 'organizations_page.dart';
import 'reports_page.dart';

/// Kerangka navigasi admin: navigation drawer berisi 6 halaman dengan badge
/// jumlah antrean dari `GET admin/summary/`, disegarkan setiap ada keputusan.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = AdminPage.summary;
  AdminSummary? _summary;

  /// (ikon, ikon terpilih, label menu, judul app bar)
  static const _items = [
    (Icons.dashboard_outlined, Icons.dashboard, 'Ringkasan', 'Ringkasan'),
    (Icons.verified_user_outlined, Icons.verified_user, 'Organisasi', 'Verifikasi organisasi'),
    (Icons.fact_check_outlined, Icons.fact_check, 'Moderasi', 'Moderasi kegiatan'),
    (Icons.category_outlined, Icons.category, 'Kategori', 'Kategori kegiatan'),
    (Icons.flag_outlined, Icons.flag, 'Laporan', 'Laporan pengguna'),
    (Icons.person_outline, Icons.person, 'Profil', 'Profil'),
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

  Widget _withBadge(int page, Widget icon) {
    final n = _badge(page) ?? 0;
    return Badge(isLabelVisible: n > 0, label: Text('$n'), child: icon);
  }

  void _open(int page) {
    setState(() => _index = page);
    _refreshSummary();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final total = _summary?.totalTindakan ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(_items[_index].$4),
        leading: Builder(
          builder: (ctx) => IconButton(
            tooltip: 'Menu admin',
            onPressed: () => Scaffold.of(ctx).openDrawer(),
            icon: Badge(isLabelVisible: total > 0, label: Text('$total'), child: const Icon(Icons.menu)),
          ),
        ),
      ),
      drawer: GlassDrawer(
        child: NavigationDrawer(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            Navigator.pop(context);
            _open(i);
          },
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.eco, color: kGreen, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'VoluGreen',
                        style: TextStyle(color: kInk, fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Admin · ${user.username}', style: const TextStyle(color: kInkMuted, fontSize: 13)),
                ],
              ),
            ),
            for (final (i, it) in _items.indexed) ...[
              if (i == AdminPage.profile) const Divider(indent: 28, endIndent: 28),
              NavigationDrawerDestination(
                icon: _withBadge(i, Icon(it.$1)),
                selectedIcon: _withBadge(i, Icon(it.$2)),
                label: Text(it.$3),
              ),
            ],
          ],
        ),
      ),
      body: switch (_index) {
        AdminPage.summary => AdminSummaryPage(onOpen: _open),
        AdminPage.organizations => OrganizationsPage(onChanged: _refreshSummary),
        AdminPage.activities => ActivityModerationPage(onChanged: _refreshSummary),
        AdminPage.categories => CategoriesPage(onChanged: _refreshSummary),
        AdminPage.reports => ReportsPage(onChanged: _refreshSummary),
        _ => const ProfileScreen(),
      },
    );
  }
}
