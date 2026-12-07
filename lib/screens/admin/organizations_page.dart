import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_widgets.dart';

/// Verifikasi organisasi penyelenggara.
/// `GET admin/organizations/?status=` dan `POST admin/organizations/<id>/decision/`.
class OrganizationsPage extends StatelessWidget {
  const OrganizationsPage({super.key, this.onChanged, this.initialFilter = OrgStatus.pending});

  /// Dipanggil setelah keputusan berhasil (untuk menyegarkan ringkasan/badge).
  final VoidCallback? onChanged;
  final String? initialFilter;

  @override
  Widget build(BuildContext context) {
    final service = AdminService.of(context);
    return AdminListView<Organization>(
      load: (status) => service.organizations(status: status),
      initialFilter: initialFilter,
      filters: const {
        OrgStatus.pending: 'Menunggu',
        OrgStatus.verified: 'Terverifikasi',
        OrgStatus.rejected: 'Ditolak',
        null: 'Semua',
      },
      noun: 'organisasi',
      searchHint: 'Cari nama, kota, atau email',
      emptyText: 'Tidak ada organisasi pada status ini',
      matches: (o, q) => [o.name, o.city, o.contactEmail, o.type].any((s) => s.toLowerCase().contains(q)),
      itemBuilder: (context, o, reload) =>
          _OrganizationCard(org: o, onDecide: (approve) => _decide(context, service, o, approve, reload)),
    );
  }

  Future<void> _decide(
    BuildContext context,
    AdminService service,
    Organization o,
    bool approve,
    Future<void> Function() reload,
  ) async {
    final d = await askDecision(context, approve: approve, subject: o.name, approveLabel: 'Verifikasi');
    if (d == null || !context.mounted) return;
    final ok = await guarded(
      context,
      () => service.decideOrganization(o.id, approve: approve),
      success: approve ? '${o.name} terverifikasi.' : '${o.name} ditolak.',
    );
    if (ok) {
      onChanged?.call();
      await reload();
    }
  }
}

class _OrganizationCard extends StatelessWidget {
  const _OrganizationCard({required this.org, required this.onDecide});
  final Organization org;
  final Future<void> Function(bool approve) onDecide;

  List<Widget> _actions({required bool closeSheet, required BuildContext context}) {
    void run(bool approve) {
      if (closeSheet) Navigator.pop(context);
      onDecide(approve);
    }

    return [
      if (!org.isVerified)
        FilledButton.icon(
          icon: const Icon(Icons.verified, size: 18),
          onPressed: () => run(true),
          label: const Text('Verifikasi'),
        ),
      if (!org.isRejected)
        OutlinedButton.icon(
          icon: const Icon(Icons.block, size: 18),
          onPressed: () => run(false),
          label: const Text('Tolak'),
        ),
    ];
  }

  void _openDetail(BuildContext context) => showDetailSheet(
    context,
    title: org.name,
    status: StatusChip(org.status, org.statusLabel),
    children: [
      DetailField('Jenis organisasi', org.type),
      DetailField('Kota', org.city),
      DetailField('Email kontak', org.contactEmail),
      DetailField('Situs web', org.website),
      DetailField('Deskripsi', org.description),
      DetailField('Diajukan', formatAdminDate(org.submittedAt)),
      if (!org.isPending) ...[
        DetailField('Diputuskan', formatAdminDate(org.verifiedAt)),
        DetailField('Diputuskan oleh', org.verifiedBy ?? '-'),
      ],
    ],
    actions: _actions(closeSheet: true, context: context),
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
                CircleAvatar(
                  radius: 18,
                  backgroundColor: kRaised,
                  child: Text(
                    org.name.isEmpty ? '?' : org.name[0].toUpperCase(),
                    style: const TextStyle(color: kInkSecondary, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(org.name, style: Theme.of(context).textTheme.titleMedium)),
                StatusChip(org.status, org.statusLabel),
              ],
            ),
            const SizedBox(height: 8),
            InfoLine(Icons.apartment, [org.type, org.city].where((e) => e.isNotEmpty).join(' · ')),
            InfoLine(Icons.mail_outline, org.contactEmail),
            InfoLine(Icons.schedule, 'Diajukan ${formatAdminDate(org.submittedAt)}'),
            if (!org.isPending && org.verifiedBy != null)
              InfoLine(Icons.how_to_reg, 'Diputuskan oleh ${org.verifiedBy}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._actions(closeSheet: false, context: context),
                TextButton(onPressed: () => _openDetail(context), child: const Text('Detail')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
