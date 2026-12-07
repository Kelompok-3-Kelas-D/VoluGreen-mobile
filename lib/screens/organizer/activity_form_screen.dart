import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';

class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key, this.existing});
  final Activity? existing;

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  late final _service = OrganizerService.of(context);
  late final _nama = TextEditingController(text: widget.existing?.nama);
  late final _desk = TextEditingController(text: widget.existing?.deskripsi);
  late final _lokasi = TextEditingController(text: widget.existing?.namaLokasi);
  late final _alamat = TextEditingController(text: widget.existing?.alamat);
  late final _kota = TextEditingController(text: widget.existing?.kota);
  late final _kuota = TextEditingController(
    text: widget.existing?.kuota.toString(),
  );
  late final _lat = TextEditingController(
    text: widget.existing?.latitude?.toString(),
  );
  late final _lng = TextEditingController(
    text: widget.existing?.longitude?.toString(),
  );
  late DateTime? _date = widget.existing?.tanggalMulai;
  int? _category;
  List<Category> _categories = [];
  String? _categoryError;
  bool _busy = false;
  Map<String, String> _local = {};
  ApiException? _server;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    for (final c in [
      _nama,
      _desk,
      _lokasi,
      _alamat,
      _kota,
      _kuota,
      _lat,
      _lng,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await _service.categories();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _categoryError = null;
        final current = widget.existing?.kategori;
        _category ??= list
            .where((c) => c.name == current)
            .map((c) => c.id)
            .firstOrNull;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _categoryError = e.message);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = (_date != null && _date!.isBefore(now)) ? _date! : now;
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 7)),
      firstDate: first,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date ?? DateTime(2000, 1, 1, 8)),
    );
    if (t == null) return;
    setState(() => _date = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  ActivityInput _input() => ActivityInput(
    nama: _nama.text,
    deskripsi: _desk.text,
    kategoriId: _category,
    tanggalMulai: _date,
    namaLokasi: _lokasi.text,
    alamat: _alamat.text,
    kota: _kota.text,
    kuota: _kuota.text,
    latitude: _lat.text,
    longitude: _lng.text,
  );

  Future<void> _submit() async {
    final input = _input();
    final errors = ActivityRules.validate(input);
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
      if (widget.existing != null) {
        await _service.updateActivity(widget.existing!.id, input);
      } else {
        await _service.createActivity(input);
      }
      if (!mounted) return;
      showSnack(context, 'Kegiatan terkirim untuk ditinjau admin.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _server = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _e(String key) => _local[key] ?? fieldError(_server, key);

  Widget _f(
    TextEditingController c,
    String label,
    String key, {
    int lines = 1,
    TextInputType? type,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      maxLines: lines,
      keyboardType: type,
      decoration: InputDecoration(labelText: label, errorText: _e(key)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final formError =
        _local[ActivityRules.formKey] ??
        _server?.errors[ActivityRules.formKey]?.first;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Ajukan kegiatan' : 'Edit draft kegiatan',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _f(_nama, 'Nama kegiatan', 'nama'),
          _f(_desk, 'Deskripsi', 'deskripsi', lines: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<int>(
              key: ValueKey('kategori-${_categories.length}'),
              initialValue: _category,
              decoration: InputDecoration(
                labelText: 'Kategori',
                errorText: _e('kategori') ?? _categoryError,
              ),
              items: [
                for (final c in _categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
          ),
          if (_categoryError != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Muat ulang kategori'),
                  onPressed: _loadCategories,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Waktu mulai',
                  errorText: _e('tanggal_mulai'),
                  suffixIcon: const Icon(Icons.calendar_month),
                ),
                child: Text(
                  _date == null
                      ? 'Pilih tanggal & jam'
                      : DateFormat('d MMM yyyy · HH.mm').format(_date!),
                ),
              ),
            ),
          ),
          _f(_lokasi, 'Nama lokasi', 'nama_lokasi'),
          _f(_alamat, 'Alamat (opsional)', 'alamat'),
          _f(_kota, 'Kota', 'kota'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _f(
                  _lat,
                  'Latitude',
                  'latitude',
                  type: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _f(
                  _lng,
                  'Longitude',
                  'longitude',
                  type: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                ),
              ),
            ],
          ),
          _f(_kuota, 'Kuota relawan', 'kuota', type: TextInputType.number),
          if (_server != null && _server!.errors.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _server!.message,
                style: TextStyle(color: errorColor),
              ),
            ),
          if (formError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(formError, style: TextStyle(color: errorColor)),
            ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: const Text('Kirim untuk ditinjau'),
          ),
        ],
      ),
    );
  }
}
