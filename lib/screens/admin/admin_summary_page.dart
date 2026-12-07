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
  static Map<String, int> countBy<T>(List<T> items, String Function(T) status, Iterable<String> keys) => {
    for (final k in keys) k: items.where((e) => status(e) == k).length,
  };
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
    setState(() {
      _future = next;
    });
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

      Widget tile(String label, int value, int page) => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onOpen(page),
          child: StatTile(label, value),
        ),
      );

      Widget section(String title) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 12),
        child: Text(title, style: text.titleLarge),
      );

      return RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _AttentionCard(summary: s),
            const SizedBox(height: 12),
            StatGrid(
              children: [
                tile('Organisasi menunggu', s.organisasiMenunggu, AdminPage.organizations),
                tile('Kegiatan menunggu', s.kegiatanMenunggu, AdminPage.activities),
                tile('Kategori aktif', s.kategoriAktif, AdminPage.categories),
                tile('Laporan terbuka', s.laporanTerbuka, AdminPage.reports),
              ],
            ),
            section('Status data'),
            AppCard(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    StatusBreakdown(
                      title: 'Organisasi',
                      counts: AdminDashboardData.countBy(d.organizations, (o) => o.status, OrgStatus.labels.keys),
                      labels: OrgStatus.labels,
                    ),
                    const Divider(height: 32),
                    StatusBreakdown(
                      title: 'Kegiatan',
                      counts: AdminDashboardData.countBy(d.activities, (a) => a.status, ModerationStatus.labels.keys),
                      labels: ModerationStatus.labels,
                    ),
                    const Divider(height: 32),
                    StatusBreakdown(
                      title: 'Laporan',
                      counts: AdminDashboardData.countBy(d.reports, (r) => r.status, ReportStatus.labels.keys),
                      labels: ReportStatus.labels,
                    ),
                    const Divider(height: 32),
                    StatusBreakdown(
                      title: 'Kategori',
                      counts: {
                        'approved': d.categories.where((c) => c.isActive).length,
                        'inactive': d.categories.where((c) => !c.isActive).length,
                      },
                      labels: const {'approved': 'Aktif', 'inactive': 'Nonaktif'},
                    ),
                  ],
                ),
              ),
            ),
            section('Perlu tindakan'),
            _QueueSection(
              title: 'Verifikasi organisasi',
              empty: 'Tidak ada organisasi yang menunggu',
              rows: [
                for (final o in pendingOrgs) (o.name, [o.type, o.city].where((e) => e.isNotEmpty).join(' · ')),
              ],
              onAll: () => widget.onOpen(AdminPage.organizations),
            ),
            const SizedBox(height: 12),
            _QueueSection(
              title: 'Moderasi kegiatan',
              empty: 'Tidak ada kegiatan yang menunggu',
              rows: [for (final a in pendingActs) (a.title, '${a.organizerName} · ${formatAdminDate(a.eventDate)}')],
              onAll: () => widget.onOpen(AdminPage.activities),
            ),
            const SizedBox(height: 12),
            _QueueSection(
              title: 'Laporan pengguna',
              empty: 'Tidak ada laporan terbuka',
              rows: [for (final r in openReports) (r.subject, '${r.reporter} · ${r.statusLabel}')],
              onAll: () => widget.onOpen(AdminPage.reports),
            ),
          ],
        ),
      );
    },
  );
}

/// Angka utama halaman: berapa hal yang menunggu keputusan admin.
class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.summary});
  final AdminSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final total = s.totalTindakan;
    final parts = [
      if (s.organisasiMenunggu > 0) '${s.organisasiMenunggu} organisasi',
      if (s.kegiatanMenunggu > 0) '${s.kegiatanMenunggu} kegiatan',
      if (s.laporanTerbuka > 0) '${s.laporanTerbuka} laporan',
    ];
    return AppCard(
      margin: EdgeInsets.zero,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusDot(total == 0 ? 'resolved' : 'pending'),
                const SizedBox(width: 8),
                Text(
                  total == 0 ? 'Antrean kosong' : 'Menunggu keputusanmu',
                  style: const TextStyle(color: kInkSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$total',
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(color: kInk, fontWeight: FontWeight.w600, fontFeatures: kTabular, height: 1),
            ),
            const SizedBox(height: 8),
            Text(
              total == 0 ? 'Semua organisasi, kegiatan, dan laporan sudah ditinjau' : parts.join(' · '),
              style: const TextStyle(color: kInkSecondary, fontSize: 14, fontFeatures: kTabular),
            ),
          ],
        ),
      ),
    );
  }
}

/// Batang bertumpuk per status + legenda jumlah. Hijau untuk yang selesai,
/// amber untuk yang menunggu, sisanya netral.
class StatusBreakdown extends StatelessWidget {
  const StatusBreakdown({super.key, required this.title, required this.counts, required this.labels});
  final String title;
  final Map<String, int> counts;
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    final filled = [
      for (final e in counts.entries)
        if (e.value > 0) e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: kInk, fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '$total total',
              style: const TextStyle(color: kInkMuted, fontSize: 12, fontFeatures: kTabular),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? const ColoredBox(color: kRaised, child: SizedBox.expand())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, e) in filled.indexed) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: e.value,
                          child: ColoredBox(color: statusColor(e.key)),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final e in counts.entries)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusDot(e.key),
                  const SizedBox(width: 8),
                  Text(labels[e.key] ?? e.key, style: const TextStyle(color: kInkSecondary, fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    '${e.value}',
                    style: const TextStyle(
                      color: kInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      fontFeatures: kTabular,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _QueueSection extends StatelessWidget {
  const _QueueSection({required this.title, required this.empty, required this.rows, required this.onAll});
  final String title;
  final String empty;
  final List<(String, String)> rows;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: kInk, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -.1),
                ),
              ),
              TextButton(onPressed: onAll, child: const Text('Lihat semua')),
            ],
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(empty, style: const TextStyle(color: kInkMuted)),
            ),
          ),
        for (final r in rows)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: Text(r.$1, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              r.$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kInkMuted),
            ),
            trailing: const Icon(Icons.chevron_right, size: 18, color: kInkMuted),
            onTap: onAll,
          ),
        if (rows.isNotEmpty) const SizedBox(height: 8),
      ],
    ),
  );
}
