import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'admin_models.dart';
import 'admin_service.dart';
import 'admin_widgets.dart';

/// Kelola kategori kegiatan: daftar, tambah, ubah, aktif/nonaktif, hapus.
/// `GET/POST admin/categories/`, `PUT/DELETE admin/categories/<id>/`.
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, this.onChanged});
  final VoidCallback? onChanged;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _list = GlobalKey<AdminListViewState<Category>>();
  late final _service = AdminService.of(context);

  Future<void> _afterChange() async {
    widget.onChanged?.call();
    await _list.currentState?.reload();
  }

  Future<void> _openForm([Category? c]) async {
    final saved = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => CategoryFormScreen(category: c, service: _service)));
    if (saved == true) await _afterChange();
  }

  Future<void> _toggle(Category c) async {
    final ok = await guarded(
      context,
      () => _service.updateCategory(c.id, name: c.name, description: c.description, isActive: !c.isActive),
      success: c.isActive ? '${c.name} dinonaktifkan.' : '${c.name} diaktifkan.',
    );
    if (ok) await _afterChange();
  }

  Future<void> _delete(Category c) async {
    if (!await confirm(context, 'Hapus kategori "${c.name}"? Kategori yang sudah dipakai kegiatan tidak bisa dihapus.') ||
        !mounted) {
      return;
    }
    final ok = await guarded(context, () => _service.deleteCategory(c.id), success: 'Kategori dihapus.');
    if (ok) await _afterChange();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AdminListView<Category>(
          key: _list,
          // Endpoint tidak punya filter, jadi status aktif disaring di perangkat.
          load: (filter) async {
            final all = await _service.categories();
            if (filter == null) return all;
            return all.where((c) => c.isActive == (filter == 'active')).toList();
          },
          filters: const {null: 'Semua', 'active': 'Aktif', 'inactive': 'Nonaktif'},
          noun: 'kategori',
          searchHint: 'Cari kategori',
          emptyText: 'Belum ada kategori. Tekan + untuk menambah.',
          bottomPadding: 88,
          matches: (c, q) => c.name.toLowerCase().contains(q) || c.description.toLowerCase().contains(q),
          itemBuilder: (context, c, reload) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.only(left: 16, right: 4),
              leading: Icon(c.isActive ? Icons.check_circle : Icons.pause_circle_outline,
                  color: c.isActive ? kGreen : Colors.grey),
              title: Text(c.name),
              subtitle: Text(c.description.isEmpty ? (c.isActive ? 'Aktif' : 'Nonaktif') : c.description,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => _openForm(c),
              trailing: PopupMenuButton<String>(
                tooltip: 'Aksi kategori',
                onSelected: (v) => switch (v) {
                  'edit' => _openForm(c),
                  'toggle' => _toggle(c),
                  _ => _delete(c),
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  PopupMenuItem(value: 'toggle', child: Text(c.isActive ? 'Nonaktifkan' : 'Aktifkan')),
                  const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Kategori'),
        ),
      );
}

/// Form tambah/ubah kategori dengan validasi lokal yang sama dengan server,
/// lalu menampilkan galat server (misal nama sudah dipakai) di bawah kolom nama.
class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key, this.category, required this.service});
  final Category? category;
  final AdminService service;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _desc = TextEditingController(text: widget.category?.description);
  late bool _active = widget.category?.isActive ?? true;
  bool _busy = false;
  String? _serverError;

  bool get _editing => widget.category != null;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverError = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final c = widget.category;
      c == null
          ? await widget.service.createCategory(name: _name.text, description: _desc.text, isActive: _active)
          : await widget.service.updateCategory(c.id, name: _name.text, description: _desc.text, isActive: _active);
      if (!mounted) return;
      showSnack(context, _editing ? 'Kategori diperbarui.' : 'Kategori ditambahkan.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _serverError = fieldError(e, 'name') ?? e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_editing ? 'Ubah kategori' : 'Tambah kategori')),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TextFormField(
              controller: _name,
              maxLength: CategoryRules.maxName,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nama kategori',
                helperText: 'Minimal ${CategoryRules.minName} karakter, harus unik.',
                errorText: _serverError,
              ),
              validator: CategoryRules.validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              title: const Text('Aktif'),
              subtitle: const Text('Kategori nonaktif tidak muncul saat penyelenggara membuat kegiatan.'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ]),
        ),
      );
}
