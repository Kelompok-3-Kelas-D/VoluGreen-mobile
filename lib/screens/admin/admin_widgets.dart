import 'package:flutter/material.dart';

import '../../widgets/common.dart';

/// Daftar admin dengan chip filter status, kolom pencarian, pull-to-refresh,
/// indikator memuat, galat + coba lagi, dan keadaan kosong.
///
/// [load] menerima filter aktif (`null` = semua). Halaman memutuskan apakah filter
/// dikirim ke server (`?status=`) atau disaring di perangkat.
class AdminListView<T> extends StatefulWidget {
  const AdminListView({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.matches,
    this.filters = const {},
    this.initialFilter,
    this.searchHint = 'Cari…',
    this.emptyText = 'Belum ada data',
    this.noun = 'data',
    this.bottomPadding = 16,
  });

  final Future<List<T>> Function(String? filter) load;
  final Widget Function(BuildContext context, T item, Future<void> Function() reload) itemBuilder;

  /// Apakah [item] cocok dengan kata kunci (sudah huruf kecil).
  final bool Function(T item, String query) matches;

  /// Nilai filter -> label chip. Kunci `null` = "Semua".
  final Map<String?, String> filters;
  final String? initialFilter;
  final String searchHint;
  final String emptyText;
  final String noun;
  final double bottomPadding;

  @override
  State<AdminListView<T>> createState() => AdminListViewState<T>();
}

class AdminListViewState<T> extends State<AdminListView<T>> {
  late String? _filter = widget.initialFilter;
  late Future<List<T>> _future = widget.load(_filter);
  final _search = TextEditingController();
  String _query = '';

  /// Memuat ulang data dari server dengan filter saat ini.
  Future<void> reload() async {
    final next = widget.load(_filter);
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {}
  }

  void _setFilter(String? f) {
    if (f == _filter) return;
    _filter = f;
    reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _controls() => Column(
    children: [
      TextField(
        controller: _search,
        decoration: InputDecoration(
          hintText: widget.searchHint,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() {
                    _search.clear();
                    _query = '';
                  }),
                ),
        ),
        onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
      ),
      if (widget.filters.isNotEmpty) ...[
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final f in widget.filters.entries)
                ChoiceChip(label: Text(f.value), selected: _filter == f.key, onSelected: (_) => _setFilter(f.key)),
            ],
          ),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: _controls()),
        Expanded(
          child: FutureBuilder<List<T>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return ErrorState(message: '${snap.error}', onRetry: reload);
              }
              final all = snap.data!;
              final items = _query.isEmpty ? all : all.where((e) => widget.matches(e, _query)).toList();
              return RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, widget.bottomPadding),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${items.length} ${widget.noun}',
                        style: const TextStyle(color: kInkMuted, fontSize: 12, fontFeatures: kTabular),
                      ),
                    ),
                    if (items.isEmpty)
                      EmptyState(text: _query.isEmpty ? widget.emptyText : 'Tidak ada hasil untuk "$_query"'),
                    for (final item in items) widget.itemBuilder(context, item, reload),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.icon = Icons.inbox_outlined});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        Icon(icon, size: 32, color: kInkMuted),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
      ],
    ),
  );
}

/// Baris ikon + teks kecil di kartu.
class InfoLine extends StatelessWidget {
  const InfoLine(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).hintColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Label + nilai di lembar detail.
class DetailField extends StatelessWidget {
  const DetailField(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).hintColor)),
        const SizedBox(height: 2),
        SelectableText(value.trim().isEmpty ? '-' : value),
      ],
    ),
  );
}

/// Lembar detail dari bawah dengan judul, chip status, isi, dan tombol aksi.
Future<T?> showDetailSheet<T>(
  BuildContext context, {
  required String title,
  required Widget status,
  required List<Widget> children,
  List<Widget> actions = const [],
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (ctx) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: .6,
    minChildSize: .35,
    maxChildSize: .92,
    builder: (ctx, scroll) => GlassSheet(
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: kHairline, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: Theme.of(ctx).textTheme.titleLarge)),
              const SizedBox(width: 8),
              status,
            ],
          ),
          const SizedBox(height: 16),
          ...children,
          if (actions.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 8, children: actions)],
        ],
      ),
    ),
  ),
);

/// Hasil dialog keputusan: setuju/tolak + catatan opsional.
class Decision {
  const Decision(this.approve, this.note);
  final bool approve;
  final String note;
}

/// Dialog konfirmasi keputusan admin. [withNote] menampilkan kolom catatan.
Future<Decision?> askDecision(
  BuildContext context, {
  required bool approve,
  required String subject,
  required String approveLabel,
  bool withNote = false,
}) {
  final note = TextEditingController();
  return showDialog<Decision>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        approve ? Icons.check_circle_outline : Icons.block,
        color: approve ? kGreen : Theme.of(ctx).colorScheme.error,
      ),
      title: Text(approve ? '$approveLabel?' : 'Tolak?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"$subject"'),
          if (withNote) ...[
            const SizedBox(height: 12),
            TextField(
              controller: note,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Catatan moderator${approve ? ' (opsional)' : ''}',
                hintText: approve ? null : 'Alasan penolakan agar penyelenggara bisa memperbaiki',
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          style: approve ? null : FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
          onPressed: () => Navigator.pop(ctx, Decision(approve, note.text.trim())),
          child: Text(approve ? approveLabel : 'Tolak'),
        ),
      ],
    ),
  );
}
