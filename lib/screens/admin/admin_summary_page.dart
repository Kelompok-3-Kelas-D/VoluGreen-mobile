import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';

/// Indeks halaman di [AdminShell], dipakai untuk pintasan dari ringkasan.
class AdminPage {
  static const summary = 0;
  static const organizations = 1;
  static const activities = 2;
  static const categories = 3;
  static const reports = 4;
  static const profile = 5;
}

/// Semua data dashboard, dimuat paralel dari 5 endpoint admin.
class AdminDashboardData {
  const AdminDashboardData({
    required this.summary,
    required this.organizations,
    required this.activities,
    required this.categories,
    required this.reports,
  });

  final AdminSummary summary;
  final List<Organization> organizations;
  final List<ModerationItem> activities;
  final List<Category> categories;
  final List<UserReport> reports;

  static Future<AdminDashboardData> load(AdminService s) async {
    final r = await Future.wait([s.summary(), s.organizations(), s.activities(), s.categories(), s.reports()]);
    return AdminDashboardData(
      summary: r[0] as AdminSummary,
      organizations: r[1] as List<Organization>,
      activities: r[2] as List<ModerationItem>,
      categories: r[3] as List<Category>,
      reports: r[4] as List<UserReport>,
    );
  }

  /// Hitung jumlah per status untuk diagram batang.
  static Map<String, int> countBy<T>(List<T> items, String Function(T) status, Iterable<String> keys) =>
      {for (final k in keys) k: items.where((e) => status(e) == k).length};
}

class AdminSummaryPage extends StatefulWidget {
  const AdminSummaryPage({super.key, required this.onOpen});
  final void Function(int page) onOpen;

  @override
  State<AdminSummaryPage> createState() => _AdminSummaryPageState();
}

class _AdminSummaryPageState extends State<AdminSummaryPage> {
  late final _service = AdminService.of(context);
  late Future<AdminDashboardData> _future = AdminDashboardData.load(_service);

  Future<void> _reload() async {
    final next = AdminDashboardData.load(_service);
    setState(() { _future = next; });
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AdminDashboardData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return ErrorState(message: '${snap.error}', onRetry: _reload);
          final d = snap.data!;
          final s = d.summary;
          final pendingOrgs = d.organizations.where((o) => o.isPending).take(3).toList();
          final pendingActs = d.activities.where((a) => a.isPending).take(3).toList();
          final openReports = d.reports.where((r) => r.isOpen).take(3).toList();
          final text = Theme.of(context).textTheme;

          Widget tile(String label, int value, IconData icon, int page) => InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onOpen(page),
                child: StatTile(label, value, icon),
              );

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Card(
                color: s.totalTindakan == 0 ? kGreen.withValues(alpha: .08) : Colors.orange.withValues(alpha: .1),
                child: ListTile(
                  leading: Icon(s.totalTindakan == 0 ? Icons.task_alt : Icons.pending_actions,
                      color: s.totalTindakan == 0 ? kGreen : Colors.orange),
                  title: Text(s.totalTindakan == 0
                      ? 'Semua beres! Tidak ada yang perlu ditindak.'
                      : '${s.totalTindakan} hal menunggu tindakanmu'),
                  subtitle: const Text('Tarik ke bawah untuk memperbarui data.'),
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children: [
                  tile('Organisasi menunggu', s.organisasiMenunggu, Icons.verified_user, AdminPage.organizations),
                  tile('Kegiatan menunggu', s.kegiatanMenunggu, Icons.fact_check, AdminPage.activities),
                  tile('Kategori aktif', s.kategoriAktif, Icons.category, AdminPage.categories),
                  tile('Laporan terbuka', s.laporanTerbuka, Icons.flag, AdminPage.reports),
                ],
              ),
              const SizedBox(height: 20),
              Text('Statistik data', style: text.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(children: [
                    StatusBreakdown(
                      title: 'Organisasi (${d.organizations.length})',
                      counts: AdminDashboardData.countBy(d.organizations, (o) => o.status, OrgStatus.labels.keys),
                      labels: OrgStatus.labels,
                    ),
                    const Divider(height: 24),
                    StatusBreakdown(
                      title: 'Kegiatan (${d.activities.length})',
                      counts:
                          AdminDashboardData.countBy(d.activities, (a) => a.status, ModerationStatus.labels.keys),
                      labels: ModerationStatus.labels,
                    ),
                    const Divider(height: 24),
                    StatusBreakdown(
                      title: 'Laporan (${d.reports.length})',
                      counts: AdminDashboardData.countBy(d.reports, (r) => r.status, ReportStatus.labels.keys),
                      labels: ReportStatus.labels,
                    ),
                    const Divider(height: 24),
                    StatusBreakdown(
                      title: 'Kategori (${d.categories.length})',
                      counts: {
                        'approved': d.categories.where((c) => c.isActive).length,
                        'inactive': d.categories.where((c) => !c.isActive).length,
                      },
                      labels: const {'approved': 'Aktif', 'inactive': 'Nonaktif'},
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              Text('Perlu tindakan', style: text.titleMedium),
              _QueueSection(
                title: 'Verifikasi organisasi',
                icon: Icons.verified_user_outlined,
                empty: 'Tidak ada organisasi yang menunggu.',
                rows: [for (final o in pendingOrgs) (o.name, [o.type, o.city].where((e) => e.isNotEmpty).join(' · '))],
                onAll: () => widget.onOpen(AdminPage.organizations),
              ),
              _QueueSection(
                title: 'Moderasi kegiatan',
                icon: Icons.fact_check_outlined,
                empty: 'Tidak ada kegiatan yang menunggu.',
                rows: [for (final a in pendingActs) (a.title, '${a.organizerName} · ${formatAdminDate(a.eventDate)}')],
                onAll: () => widget.onOpen(AdminPage.activities),
              ),
              _QueueSection(
                title: 'Laporan pengguna',
                icon: Icons.flag_outlined,
                empty: 'Tidak ada laporan terbuka.',
                rows: [for (final r in openReports) (r.subject, '${r.reporter} · ${r.statusLabel}')],
                onAll: () => widget.onOpen(AdminPage.reports),
              ),
            ]),
          );
        },
      );
}

/// Diagram batang bertumpuk sederhana + legenda jumlah per status.
class StatusBreakdown extends StatelessWidget {
  const StatusBreakdown({super.key, required this.title, required this.counts, required this.labels});
  final String title;
  final Map<String, int> counts;
  final Map<String, String> labels;

  static Color colorOf(String status) => switch (status) {
        'verified' || 'approved' || 'resolved' => Colors.green,
        'rejected' => Colors.red,
        'pending' || 'open' => Colors.orange,
        'reviewing' => Colors.blue,
        _ => Colors.blueGrey,
      };

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 10,
          child: total == 0
              ? ColoredBox(color: Colors.grey.shade200, child: const SizedBox.expand())
              : Row(children: [
                  for (final e in counts.entries)
                    if (e.value > 0) Expanded(flex: e.value, child: ColoredBox(color: colorOf(e.key))),
                ]),
        ),
      ),
      const SizedBox(height: 6),
      Wrap(spacing: 12, runSpacing: 4, children: [
        for (final e in counts.entries)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 8, height: 8, decoration: BoxDecoration(color: colorOf(e.key), shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text('${labels[e.key] ?? e.key}: ${e.value}', style: Theme.of(context).textTheme.bodySmall),
          ]),
      ]),
    ]);
  }
}

class _QueueSection extends StatelessWidget {
  const _QueueSection({
    required this.title,
    required this.icon,
    required this.empty,
    required this.rows,
    required this.onAll,
  });
  final String title;
  final IconData icon;
  final String empty;
  final List<(String, String)> rows;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(top: 8),
        child: Column(children: [
          ListTile(
            leading: Icon(icon, color: kGreen),
            title: Text(title),
            trailing: TextButton(onPressed: onAll, child: const Text('Lihat semua')),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(empty, style: TextStyle(color: Theme.of(context).hintColor)),
              ),
            ),
          for (final r in rows)
            ListTile(
              dense: true,
              title: Text(r.$1, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(r.$2, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: onAll,
            ),
        ]),
      );
}
