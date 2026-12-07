import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_widgets.dart';

/// Penanganan laporan pengguna: `GET admin/reports/` dan `PATCH admin/reports/<id>/`.
/// Endpoint tidak punya filter, jadi status disaring di perangkat.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, this.onChanged, this.initialFilter = 'unresolved'});

  final VoidCallback? onChanged;
  final String? initialFilter;

  @override
  Widget build(BuildContext context) {
    final service = AdminService.of(context);
    return AdminListView<UserReport>(
      load: (filter) async {
        final all = await service.reports();
        return switch (filter) {
          null => all,
          'unresolved' => all.where((r) => r.isOpen).toList(),
          _ => all.where((r) => r.status == filter).toList(),
        };
      },
      initialFilter: initialFilter,
      filters: const {
        'unresolved': 'Belum selesai',
        ReportStatus.open: 'Baru',
        ReportStatus.reviewing: 'Ditinjau',
        ReportStatus.resolved: 'Selesai',
        null: 'Semua',
      },
      noun: 'laporan',
      searchHint: 'Cari subjek, isi, atau pelapor',
      emptyText: 'Tidak ada laporan pada status ini',
      matches: (r, q) => [r.subject, r.details, r.reporter].any((s) => s.toLowerCase().contains(q)),
      itemBuilder: (context, r, reload) => _ReportCard(
        report: r,
        onStatus: (status) async {
          final ok = await guarded(context, () => service.updateReportStatus(r.id, status),
              success: 'Laporan ditandai "${ReportStatus.labels[status]}".');
          if (ok) {
            onChanged?.call();
            await reload();
          }
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.onStatus});
  final UserReport report;
  final Future<void> Function(String status) onStatus;

  static const _icons = {
    ReportStatus.open: Icons.mark_email_unread_outlined,
    ReportStatus.reviewing: Icons.manage_search,
    ReportStatus.resolved: Icons.task_alt,
  };

  Widget _statusPicker({VoidCallback? before}) => SegmentedButton<String>(
        showSelectedIcon: false,
        segments: [
          for (final s in ReportStatus.labels.entries)
            ButtonSegment(value: s.key, label: Text(s.value), icon: Icon(_icons[s.key], size: 18)),
        ],
        selected: {report.status},
        onSelectionChanged: (sel) {
          before?.call();
          onStatus(sel.first);
        },
      );

  void _openDetail(BuildContext context) => showDetailSheet(
        context,
        title: report.subject,
        status: StatusChip(report.status, report.statusLabel),
        children: [
          DetailField('Pelapor', report.reporter),
          DetailField('Dikirim', formatAdminDate(report.createdAt)),
          DetailField('Isi laporan', report.details),
          Text('Ubah status', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          _statusPicker(before: () => Navigator.pop(context)),
        ],
      );

  @override
  Widget build(BuildContext context) => GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDetail(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Text(report.subject, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(width: 8),
                StatusChip(report.status, report.statusLabel),
              ]),
              InfoLine(Icons.person_outline, report.reporter),
              InfoLine(Icons.schedule, formatAdminDate(report.createdAt)),
              const SizedBox(height: 8),
              Text(report.details, maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: _statusPicker()),
            ]),
          ),
        ),
      );
}
