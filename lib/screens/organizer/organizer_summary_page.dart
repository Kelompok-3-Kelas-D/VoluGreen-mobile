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
          final text = Theme.of(context).textTheme;
          final totals = d.totals;

          Widget tile(String label, int value, IconData icon) => InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onOpen(OrganizerPage.activities),
                child: StatTile(label, value, icon),
              );

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (!s.isVerified)
                Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.hourglass_top, color: Colors.orange),
                    title: Text(s.isRejected
                        ? 'Verifikasi organisasi ditolak'
                        : 'Organisasi menunggu verifikasi admin'),
                    subtitle: const Text('Kegiatan baru dapat terbit setelah organisasi terverifikasi.'),
                  ),
                ),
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
                childAspectRatio: 1.5,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children: [
                  tile('Total kegiatan', s.totalKegiatan, Icons.event),
                  tile('Menunggu tinjauan', s.draft, Icons.hourglass_empty),
                  tile('Terbit', s.terbit, Icons.public),
                  tile('Pendaftar menunggu', s.pendaftarMenunggu, Icons.person_add_alt),
                  tile('Perlu laporan dampak', s.perluLaporanDampak, Icons.eco),
                ],
              ),
              const SizedBox(height: 20),
              Text('Status kegiatan', style: text.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: ActivityStatusBar(draft: s.draft, terbit: s.terbit, diarsipkan: s.diarsipkan),
                ),
              ),
              const SizedBox(height: 20),
              Text('Total dampak tercatat', style: text.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _Impact('${formatNumber(totals.sampahKg)} kg', 'Sampah'),
                    _Impact('${totals.pohonDitanam}', 'Pohon'),
                    _Impact('${formatNumber(totals.areaDibersihkanM2)} m²', 'Area'),
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              Text('Perlu tindakan', style: text.titleMedium),
              _QueueSection(
                title: 'Pendaftar menunggu',
                icon: Icons.person_add_alt,
                empty: 'Tidak ada pendaftar yang menunggu.',
                rows: [
                  for (final a in d.withPendingApplicants.take(3))
                    _QueueRow(a.nama, '${a.pendaftarMenunggu} menunggu · ${formatDate(a.tanggalMulai)}',
                        () => _open(ApplicationsScreen(activity: a))),
                ],
                onAll: () => widget.onOpen(OrganizerPage.activities),
              ),
              _QueueSection(
                title: 'Laporan dampak',
                icon: Icons.eco_outlined,
                empty: 'Semua kegiatan yang lewat sudah punya laporan.',
                rows: [
                  for (final a in d.needingImpact.take(3))
                    _QueueRow(a.nama, 'Belum ada laporan · ${formatDate(a.tanggalMulai)}',
                        () => _open(ImpactScreen(activity: a))),
                ],
                onAll: () => widget.onOpen(OrganizerPage.activities),
              ),
            ]),
          );
        },
      );
}

class _Impact extends StatelessWidget {
  const _Impact(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]);
}

class _QueueRow {
  const _QueueRow(this.title, this.subtitle, this.onTap);
  final String title;
  final String subtitle;
  final VoidCallback onTap;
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
  final List<_QueueRow> rows;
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
              title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(r.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: r.onTap,
            ),
        ]),
      );
}
