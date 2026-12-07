import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common.dart';
import 'organizer_models.dart';

/// Batang bertumpuk status kegiatan, sama dengan diagram status di ringkasan admin.
class ActivityStatusBar extends StatelessWidget {
  const ActivityStatusBar({super.key, required this.draft, required this.terbit, required this.diarsipkan});
  final int draft;
  final int terbit;
  final int diarsipkan;

  @override
  Widget build(BuildContext context) => StatusBreakdown(
    counts: {ActivityStatus.draft: draft, ActivityStatus.published: terbit, ActivityStatus.archived: diarsipkan},
    labels: ActivityStatus.labels,
  );
}

/// Dialog tolak pendaftar dengan catatan opsional (`pesan`, maks 500 karakter).
/// Mengembalikan catatan (boleh kosong) atau `null` bila dibatalkan.
Future<String?> askRejectNote(BuildContext context, {required String volunteer}) => showDialog<String>(
      context: context,
      builder: (_) => _RejectDialog(volunteer: volunteer),
    );

class _RejectDialog extends StatefulWidget {
  const _RejectDialog({required this.volunteer});
  final String volunteer;

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final err = ApplicationRules.validateNote(_note.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.pop(context, _note.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Tolak pendaftar?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('"${widget.volunteer}"'),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Catatan untuk relawan (opsional)',
              errorText: _error,
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: _submit,
            child: const Text('Tolak'),
          ),
        ],
      );
}

/// Dialog jam kontribusi saat menandai relawan hadir. Kosong = 3 jam (bawaan server).
/// Mengembalikan jam (>= 0) atau `null` bila dibatalkan.
Future<int?> askContributionHours(BuildContext context, {required String volunteer}) => showDialog<int>(
      context: context,
      builder: (_) => _HoursDialog(volunteer: volunteer),
    );

class _HoursDialog extends StatefulWidget {
  const _HoursDialog({required this.volunteer});
  final String volunteer;

  @override
  State<_HoursDialog> createState() => _HoursDialogState();
}

class _HoursDialogState extends State<_HoursDialog> {
  final _hours = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  void _submit() {
    final err = ApplicationRules.validateHours(_hours.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.pop(context, ApplicationRules.parseHours(_hours.text));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Tandai hadir?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('"${widget.volunteer}"'),
          const SizedBox(height: 12),
          TextField(
            controller: _hours,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))],
            decoration: InputDecoration(
              labelText: 'Jam kontribusi',
              hintText: 'Kosongkan untuk ${ApplicationRules.defaultHours} jam',
              errorText: _error,
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: _submit, child: const Text('Tandai hadir')),
        ],
      );
}
