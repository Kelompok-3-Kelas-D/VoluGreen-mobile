import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_widgets.dart';

/// Moderasi kegiatan dari dua sumber (kegiatan penyelenggara & antrean moderasi).
/// `GET admin/activities/?status=` dan
/// `POST admin/activities/<organizer|moderation>/<id>/decision/`.
class ActivityModerationPage extends StatelessWidget {
  const ActivityModerationPage({super.key, this.onChanged, this.initialFilter = ModerationStatus.pending});

  final VoidCallback? onChanged;
  final String? initialFilter;

  @override
  Widget build(BuildContext context) {
    final service = AdminService.of(context);
    return AdminListView<ModerationItem>(
      load: (status) => service.activities(status: status),
      initialFilter: initialFilter,
      filters: const {
        ModerationStatus.pending: 'Menunggu',
        ModerationStatus.approved: 'Disetujui',
        ModerationStatus.rejected: 'Ditolak',
        null: 'Semua',
      },
      noun: 'kegiatan',
      searchHint: 'Cari judul, penyelenggara, lokasi',
      emptyText: 'Tidak ada kegiatan pada status ini',
      matches: (a, q) =>
          [a.title, a.organizerName, a.location, a.category ?? ''].any((s) => s.toLowerCase().contains(q)),
      itemBuilder: (context, a, reload) =>
          _ModerationCard(item: a, onDecide: (approve) => _decide(context, service, a, approve, reload)),
    );
  }

  Future<void> _decide(
    BuildContext context,
    AdminService service,
    ModerationItem a,
    bool approve,
    Future<void> Function() reload,
  ) async {
    final d = await askDecision(
      context,
      approve: approve,
      subject: a.title,
      approveLabel: 'Terbitkan',
      withNote: !a.fromOrganizer,
    );
    if (d == null || !context.mounted) return;
    // Server menolak penerbitan kegiatan penyelenggara yang organisasinya belum
    // terverifikasi; pesannya ditampilkan oleh `guarded`.
    final ok = await guarded(
      context,
      () => service.decideActivity(a, approve: approve, note: d.note),
      success: approve ? 'Kegiatan diterbitkan.' : 'Kegiatan ditolak.',
    );
    if (ok) {
      onChanged?.call();
      await reload();
    }
  }
}

class _ModerationCard extends StatelessWidget {
  const _ModerationCard({required this.item, required this.onDecide});
  final ModerationItem item;
  final Future<void> Function(bool approve) onDecide;

  List<Widget> _actions(BuildContext context, {required bool closeSheet}) {
    void run(bool approve) {
      if (closeSheet) Navigator.pop(context);
      onDecide(approve);
    }

    return [
      if (item.status != ModerationStatus.approved)
        FilledButton.icon(
          icon: const Icon(Icons.publish, size: 18),
          onPressed: () => run(true),
          label: const Text('Terbitkan'),
        ),
      if (item.status != ModerationStatus.rejected)
        OutlinedButton.icon(
          icon: const Icon(Icons.block, size: 18),
          onPressed: () => run(false),
          label: const Text('Tolak'),
        ),
    ];
  }

  void _openDetail(BuildContext context) => showDetailSheet(
    context,
    title: item.title,
    status: StatusChip(item.status, item.statusLabel),
    children: [
      DetailField('Sumber', item.sourceLabel),
      DetailField('Penyelenggara', item.organizerName),
      DetailField('Kategori', item.category ?? '-'),
      DetailField('Tanggal kegiatan', formatAdminDate(item.eventDate)),
      DetailField('Lokasi', item.location),
      if (!item.fromOrganizer) DetailField('Catatan moderator', item.moderatorNote),
      if (item.fromOrganizer)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('Kegiatan penyelenggara hanya bisa diterbitkan bila organisasinya sudah terverifikasi.'),
        ),
    ],
    actions: _actions(context, closeSheet: true),
  );

  @override
  Widget build(BuildContext context) => AppCard(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openDetail(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(item.title, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(width: 8),
                StatusChip(item.status, item.statusLabel),
              ],
            ),
            const SizedBox(height: 4),
            Text(item.sourceLabel, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: kInkMuted)),
            InfoLine(Icons.groups_outlined, item.organizerName),
            InfoLine(Icons.category_outlined, item.category ?? 'Tanpa kategori'),
            InfoLine(Icons.event, formatAdminDate(item.eventDate)),
            InfoLine(Icons.place_outlined, item.location),
            if (item.moderatorNote.isNotEmpty) InfoLine(Icons.sticky_note_2_outlined, item.moderatorNote),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._actions(context, closeSheet: false),
                TextButton(onPressed: () => _openDetail(context), child: const Text('Detail')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
