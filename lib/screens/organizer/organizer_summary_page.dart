import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../widgets/common.dart';
import 'applications_screen.dart';
import 'impact_screen.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';
import 'organizer_widgets.dart';

/// Indeks halaman di [OrganizerShell], dipakai untuk pintasan dari ringkasan.
class OrganizerPage {
  static const summary = 0;
  static const activities = 1;
  static const profile = 2;
}

/// Data dashboard, dimuat paralel dari `organizer/summary/` dan `organizer/activities/`.
class OrganizerDashboardData {
  const OrganizerDashboardData({required this.summary, required this.activities});

  final OrganizerSummary summary;
  final List<Activity> activities;

  /// Kegiatan yang punya pendaftar menunggu keputusan.
  List<Activity> get withPendingApplicants => activities.where((a) => a.hasPendingApplicants).toList();

  /// Kegiatan yang sudah lewat tetapi belum punya laporan dampak.
  List<Activity> get needingImpact => activities.where((a) => a.needsImpactReport).toList();

  ImpactTotals get totals => ImpactTotals.of(activities);

  static Future<OrganizerDashboardData> load(OrganizerService s) async {
    final r = await Future.wait([s.summary(), s.activities()]);
    return OrganizerDashboardData(summary: r[0] as OrganizerSummary, activities: r[1] as List<Activity>);
  }
}

class OrganizerSummaryPage extends StatefulWidget {
  const OrganizerSummaryPage({super.key, required this.active, required this.onOpen, this.onChanged});

  /// Halaman sedang tampil; data dimuat ulang setiap kali tab ini dibuka kembali.
  final bool active;
  final void Function(int page) onOpen;
  final VoidCallback? onChanged;

  @override
  State<OrganizerSummaryPage> createState() => _OrganizerSummaryPageState();
}

class _OrganizerSummaryPageState extends State<OrganizerSummaryPage> {
  late final _service = OrganizerService.of(context);
  late Future<OrganizerDashboardData> _future = OrganizerDashboardData.load(_service);

  Future<void> _reload() async {
    final next = OrganizerDashboardData.load(_service);
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant OrganizerSummaryPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _reload();
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    widget.onChanged?.call();
    await _reload();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<OrganizerDashboardData>(
    future: _future,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snap.hasError) return ErrorState(message: '${snap.error}', onRetry: _reload);
      final d = snap.data!;
      final s = d.summary;
      final totals = d.totals;
      final text = Theme.of(context).textTheme;

      Widget tile(String label, int value) => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onOpen(OrganizerPage.activities),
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
            if (!s.isVerified) ...[
              AppCard(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: StatusDot(s.isRejected ? 'rejected' : 'pending'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.isRejected ? 'Verifikasi organisasi ditolak' : 'Organisasi menunggu verifikasi admin',
                              style: text.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Kegiatan baru dapat terbit setelah organisasi terverifikasi',
                              style: TextStyle(color: kInkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            _AttentionCard(summary: s),
            const SizedBox(height: 12),
            StatGrid(
              children: [
                tile('Total kegiatan', s.totalKegiatan),
                tile('Menunggu tinjauan', s.draft),
                tile('Terbit', s.terbit),
                tile('Pendaftar menunggu', s.pendaftarMenunggu),
                tile('Perlu laporan dampak', s.perluLaporanDampak),
              ],
            ),
            section('Dampak tercatat'),
            AppCard(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(child: _Impact(formatNumber(totals.sampahKg), 'kg', 'Sampah terkumpul')),
                      const VerticalDivider(width: 1),
                      Expanded(child: _Impact('${totals.pohonDitanam}', '', 'Pohon ditanam')),
                      const VerticalDivider(width: 1),
                      Expanded(child: _Impact(formatNumber(totals.areaDibersihkanM2), 'm²', 'Area dibersihkan')),
                    ],
                  ),
                ),
              ),
            ),
            section('Status kegiatan'),
            AppCard(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ActivityStatusBar(draft: s.draft, terbit: s.terbit, diarsipkan: s.diarsipkan),
              ),
            ),
            section('Perlu tindakan'),
            _QueueSection(
              title: 'Pendaftar menunggu',
              empty: 'Tidak ada pendaftar yang menunggu',
              rows: [
                for (final a in d.withPendingApplicants.take(3))
                  _QueueRow(
                    a.nama,
                    '${a.pendaftarMenunggu} menunggu · ${formatDateShort(a.tanggalMulai)}',
                    () => _open(ApplicationsScreen(activity: a)),
                  ),
              ],
              onAll: () => widget.onOpen(OrganizerPage.activities),
            ),
            const SizedBox(height: 12),
            _QueueSection(
              title: 'Laporan dampak',
              empty: 'Semua kegiatan yang sudah lewat punya laporan',
              rows: [
                for (final a in d.needingImpact.take(3))
                  _QueueRow(
                    a.nama,
                    'Belum ada laporan · ${formatDateShort(a.tanggalMulai)}',
                    () => _open(ImpactScreen(activity: a)),
                  ),
              ],
              onAll: () => widget.onOpen(OrganizerPage.activities),
            ),
          ],
        ),
      );
    },
  );
}

/// Angka utama halaman: berapa hal yang menunggu tindakan penyelenggara.
class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.summary});
  final OrganizerSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final total = s.totalTindakan;
    final parts = [
      if (s.pendaftarMenunggu > 0) '${s.pendaftarMenunggu} pendaftar',
      if (s.perluLaporanDampak > 0) '${s.perluLaporanDampak} laporan dampak',
    ];
    return AppCard(
      margin: EdgeInsets.zero,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusDot(total == 0 ? 'resolved' : 'pending'),
                const SizedBox(width: 8),
                Text(
                  total == 0 ? 'Tidak ada antrean' : 'Menunggu tindakanmu',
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
              total == 0 ? 'Semua pendaftar sudah diputuskan dan laporan dampak sudah dikirim' : parts.join(' · '),
              style: const TextStyle(color: kInkSecondary, fontSize: 14, fontFeatures: kTabular),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu angka dampak: nilai besar, satuan kecil, label di bawah.
class _Impact extends StatelessWidget {
  const _Impact(this.value, this.unit, this.label);
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text.rich(
        TextSpan(
          text: value,
          children: [
            if (unit.isNotEmpty)
              TextSpan(
                text: ' $unit',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: kInkMuted),
              ),
          ],
        ),
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kGreen, fontFeatures: kTabular),
      ),
      const SizedBox(height: 4),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(color: kInkSecondary, fontSize: 12)),
    ],
  );
}

class _QueueRow {
  const _QueueRow(this.title, this.subtitle, this.onTap);
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _QueueSection extends StatelessWidget {
  const _QueueSection({required this.title, required this.empty, required this.rows, required this.onAll});
  final String title;
  final String empty;
  final List<_QueueRow> rows;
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
            title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              r.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kInkMuted),
            ),
            trailing: const Icon(Icons.chevron_right, size: 18, color: kInkMuted),
            onTap: r.onTap,
          ),
        if (rows.isNotEmpty) const SizedBox(height: 8),
      ],
    ),
  );
}
