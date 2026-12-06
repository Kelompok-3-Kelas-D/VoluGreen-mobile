import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';

/// Form laporan untuk semua pengguna yang sudah masuk: `POST admin/reports/`.
/// Dibuka dari Profil ("Laporkan masalah") atau dari detail kegiatan
/// ("Laporkan kegiatan", dengan [activityName] terisi).
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key, this.activityName});
  final String? activityName;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  static const topics = {
    'activity': 'Kegiatan bermasalah',
    'organizer': 'Penyelenggara',
    'bug': 'Masalah aplikasi',
    'other': 'Lainnya',
  };

  final _form = GlobalKey<FormState>();
  late String _topic = widget.activityName == null ? 'bug' : 'activity';
  late final _subject = TextEditingController(text: widget.activityName);
  final _details = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _details.dispose();
    super.dispose();
  }

  /// Subjek yang dikirim: "[Topik] subjek", dipotong agar muat di kolom server.
  String get _fullSubject {
    final s = '[${topics[_topic]}] ${_subject.text.trim()}';
    return s.length > ReportRules.maxSubject ? s.substring(0, ReportRules.maxSubject) : s;
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AdminService.of(context).submitReport(subject: _fullSubject, details: _details.text);
      if (!mounted) return;
      showSnack(context, 'Laporan terkirim. Admin akan meninjaunya.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.activityName == null ? 'Laporkan masalah' : 'Laporkan kegiatan')),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const Text('Laporan dikirim ke admin VoluGreen dan bisa dipantau statusnya oleh admin.'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _topic,
              decoration: const InputDecoration(labelText: 'Jenis laporan'),
              items: [for (final t in topics.entries) DropdownMenuItem(value: t.key, child: Text(t.value))],
              onChanged: (v) => setState(() => _topic = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subject,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Subjek', hintText: 'Ringkasan singkat masalah'),
              validator: ReportRules.validateSubject,
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _details,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Detail',
                hintText: 'Apa yang terjadi, kapan, dan di mana?',
                alignLabelWithHint: true,
              ),
              validator: ReportRules.validateDetails,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _submit,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Kirim laporan'),
            ),
          ]),
        ),
      );
}
