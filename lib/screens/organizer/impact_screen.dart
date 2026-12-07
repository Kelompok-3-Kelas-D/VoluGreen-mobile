import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';

/// Modul 4: catat/ubah dampak kegiatan (sampah, pohon, area) setelah kegiatan berlangsung.
/// Nilai awal diambil dari `GET organizer/activities/<id>/impact/`.
class ImpactScreen extends StatefulWidget {
  const ImpactScreen({super.key, required this.activity});
  final Activity activity;

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  late final _service = OrganizerService.of(context);
  final _trash = TextEditingController(text: '0');
  final _trees = TextEditingController(text: '0');
  final _area = TextEditingController(text: '0');
  final _note = TextEditingController();
  bool _loading = true;
  bool _hasReport = false;
  String? _loadError;
  bool _busy = false;
  Map<String, String> _local = {};
  ApiException? _server;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_trash, _trees, _area, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final r = await _service.impact(widget.activity.id);
      if (!mounted) return;
      setState(() {
        _hasReport = r != null;
        if (r != null) {
          _trash.text = formatNumber(r.sampahKg);
          _trees.text = '${r.pohonDitanam}';
          _area.text = '${r.areaDibersihkanM2}';
          _note.text = r.catatan;
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final input = ImpactInput(
      sampahKg: _trash.text,
      pohonDitanam: _trees.text,
      areaDibersihkanM2: _area.text,
      catatan: _note.text,
    );
    final errors = ImpactRules.validate(input);
    if (errors.isNotEmpty) {
      setState(() {
        _local = errors;
        _server = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _local = {};
      _server = null;
    });
    try {
      await _service.saveImpact(widget.activity.id, input);
      if (!mounted) return;
      showSnack(context, 'Laporan dampak tersimpan.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _server = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _e(String key) => _local[key] ?? fieldError(_server, key);

  Widget _f(TextEditingController c, String label, String key, {int lines = 1, bool number = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          maxLines: lines,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
          decoration: InputDecoration(labelText: label, errorText: _e(key)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_loadError != null) {
      body = ErrorState(message: _loadError!, onRetry: _load);
    } else {
      body = ListView(padding: const EdgeInsets.all(16), children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            _hasReport
                ? 'Laporan dampak sudah tercatat. Kamu bisa mengubahnya.'
                : 'Belum ada laporan. Isi 0 bila tidak ada.',
            style: TextStyle(color: Theme.of(context).hintColor),
          ),
        ),
        _f(_trash, 'Sampah terkumpul (kg)', 'sampah_terkumpul_kg'),
        _f(_trees, 'Pohon ditanam', 'pohon_ditanam'),
        _f(_area, 'Area dibersihkan (m²)', 'area_dibersihkan_m2'),
        _f(_note, 'Catatan', 'catatan', lines: 3, number: false),
        if (_server != null && _server!.errors.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_server!.message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('Simpan laporan')),
      ]);
    }
    return Scaffold(appBar: AppBar(title: Text('Dampak · ${widget.activity.nama}')), body: body);
  }
}
