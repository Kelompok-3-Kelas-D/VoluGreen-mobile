import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../widgets/common.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';
import 'organizer_widgets.dart';

/// Modul 4: tinjau pendaftar, terima/tolak sebelum acara, lalu tandai hadir/tidak hadir setelah acara.
/// Tombol yang tampil mengikuti [ApplicationRules.allowedTargets] (sama dengan aturan server).
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key, required this.activity});
  final Activity activity;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  late final _service = OrganizerService.of(context);
  late Future<List<Registration>> _future = _service.applications(
    widget.activity.id,
  );
  String? _filter;

  Future<void> _reload() async {
    final next = _service.applications(widget.activity.id);
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {}
  }

  static const _doneMessages = {
    ApplicationStatus.accepted: 'Pendaftar diterima.',
    ApplicationStatus.rejected: 'Pendaftar ditolak.',
    ApplicationStatus.completed: 'Kehadiran dicatat.',
    ApplicationStatus.absent: 'Ditandai tidak hadir.',
  };

  Future<void> _setStatus(Registration r, String target) async {
    final name = r.namaRelawan ?? 'Relawan';
    var note = '';
    int? hours;
    if (target == ApplicationStatus.rejected) {
      final n = await askRejectNote(context, volunteer: name);
      if (n == null || !mounted) return;
      note = n;
    } else if (target == ApplicationStatus.completed) {
      final h = await askContributionHours(context, volunteer: name);
      if (h == null || !mounted) return;
      hours = h;
    }
    await guarded(context, () async {
      await _service.updateApplication(r.id, target, note: note, hours: hours);
    }, success: _doneMessages[target]);
    if (mounted) await _reload();
  }

  Widget _filterChips(List<Registration> rows) {
    final counts = ApplicationRules.countByStatus(rows);
    final shown = [
      for (final s in ApplicationStatus.labels.keys)
        if ((counts[s] ?? 0) > 0) s,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        ChoiceChip(
          label: Text('Semua (${rows.length})'),
          selected: _filter == null,
          onSelected: (_) => setState(() => _filter = null),
        ),
        for (final s in shown)
          ChoiceChip(
            label: Text('${ApplicationStatus.labels[s]} (${counts[s]})'),
            selected: _filter == s,
            onSelected: (_) => setState(() => _filter = s),
          ),
      ],
    );
  }

  Widget _card(BuildContext context, Registration r) {
    final started = ApplicationRules.hasStarted(widget.activity.tanggalMulai);
    final targets = ApplicationRules.allowedTargets(r.status, started: started);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    r.namaRelawan ?? 'Relawan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusChip(r.status, r.statusLabel),
              ],
            ),
            const SizedBox(height: 6),
            Text('Motivasi: ${r.motivasi}'),
            Text('Kontak darurat: ${r.kontakDarurat}'),
            if (r.pengalaman.isNotEmpty) Text('Pengalaman: ${r.pengalaman}'),
            if (r.kebutuhanKhusus.isNotEmpty)
              Text('Kebutuhan khusus: ${r.kebutuhanKhusus}'),
            if (r.pesanPenyelenggara.isNotEmpty)
              Text('Catatanmu: ${r.pesanPenyelenggara}'),
            if (r.status == ApplicationStatus.completed)
              Text('Kontribusi: ${r.jamKontribusi} jam'),
            if (targets.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  if (targets.contains(ApplicationStatus.accepted))
                    FilledButton.tonal(
                      onPressed: () =>
                          _setStatus(r, ApplicationStatus.accepted),
                      child: const Text('Terima'),
                    ),
                  if (targets.contains(ApplicationStatus.rejected))
                    OutlinedButton(
                      onPressed: () =>
                          _setStatus(r, ApplicationStatus.rejected),
                      child: const Text('Tolak'),
                    ),
                  if (targets.contains(ApplicationStatus.completed))
                    FilledButton.tonal(
                      onPressed: () =>
                          _setStatus(r, ApplicationStatus.completed),
                      child: const Text('Hadir'),
                    ),
                  if (targets.contains(ApplicationStatus.absent))
                    OutlinedButton(
                      onPressed: () => _setStatus(r, ApplicationStatus.absent),
                      child: const Text('Tidak hadir'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pendaftar · ${widget.activity.nama}')),
      body: FutureBuilder<List<Registration>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError)
            return ErrorState(message: '${snap.error}', onRetry: _reload);
          final all = snap.data!;
          final rows = _filter == null
              ? all
              : all.where((r) => r.status == _filter).toList();
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (all.isNotEmpty) ...[
                  _filterChips(all),
                  const SizedBox(height: 12),
                ],
                if (all.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        'Belum ada relawan yang mendaftar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    ),
                  ),
                for (final r in rows) _card(context, r),
              ],
            ),
          );
        },
      ),
    );
  }
}
