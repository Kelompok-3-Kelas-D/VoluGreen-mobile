import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/api_client.dart';

import 'surfaces.dart';

export 'activity_cover.dart';
export 'surfaces.dart';

/// Aksen merek, satu-satunya warna di kerangka aplikasi.
const kGreen = Color(0xFF17694A);

/// Ramp netral dengan sedikit rona lumut. Permukaan, garis, dan teks diambil
/// dari sini agar warna tersisa untuk status dan aksi utama.
const kPage = kPageTint;
const kCard = Color(0xFFFFFFFF);
const kRaised = Color(0xFFE8EEE9);
const kInk = Color(0xFF18201B);
const kInkSecondary = Color(0xFF4F5952);
const kInkMuted = Color(0xFF6B756E);
const kHairline = Color(0x1418201B); // kInk pada 8%

/// Warna status yang diredam: hijau untuk selesai, amber untuk menunggu,
/// bata untuk ditolak, sisanya netral.
const kAmber = Color(0xFFB7791F);
const kBrick = Color(0xFFB5452F);
const kNeutralStatus = Color(0xFF9AA39C);

/// Figur angka sejajar untuk statistik dan hitungan.
const kTabular = [FontFeature.tabularFigures()];

enum StatusTone { done, waiting, rejected, neutral }

StatusTone statusTone(String status) => switch (status.toLowerCase()) {
  'accepted' || 'completed' || 'attended' || 'approved' || 'verified' || 'published' || 'resolved' => StatusTone.done,
  'pending' || 'draft' || 'open' || 'reviewing' => StatusTone.waiting,
  'rejected' || 'absent' || 'cancelled' => StatusTone.rejected,
  _ => StatusTone.neutral,
};

Color statusColor(String status) => switch (statusTone(status)) {
  StatusTone.done => kGreen,
  StatusTone.waiting => status == 'reviewing' ? kInkMuted : kAmber,
  StatusTone.rejected => kBrick,
  StatusTone.neutral => kNeutralStatus,
};

/// Titik status: penuh untuk status yang sudah final, cincin untuk yang
/// masih menunggu keputusan.
class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {super.key, this.size = 8});
  final String status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    final open = statusTone(status) == StatusTone.waiting;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: open ? null : c,
        border: open ? Border.all(color: c, width: 1.5) : null,
      ),
    );
  }
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), backgroundColor: error ? Theme.of(context).colorScheme.error : null),
    );
}

/// Menjalankan [action], menampilkan snackbar bila gagal. Mengembalikan true jika berhasil.
Future<bool> guarded(BuildContext context, Future<void> Function() action, {String? success}) async {
  try {
    await action();
    HapticFeedback.lightImpact();
    if (context.mounted && success != null) showSnack(context, success);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
    return false;
  }
}

/// Daftar dengan pull-to-refresh, indikator memuat, error + coba lagi, dan keadaan kosong.
class AsyncListView<T> extends StatefulWidget {
  const AsyncListView({
    super.key,
    required this.load,
    required this.itemBuilder,
    this.emptyText = 'Belum ada data',
    this.header,
    this.padding = const EdgeInsets.all(16),
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function() reload) itemBuilder;
  final String emptyText;
  final Widget? header;
  final EdgeInsets padding;

  @override
  State<AsyncListView<T>> createState() => AsyncListViewState<T>();
}

class AsyncListViewState<T> extends State<AsyncListView<T>> {
  late Future<List<T>> _future = widget.load();

  Future<void> reload() async {
    final next = widget.load();
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorState(message: '${snap.error}', onRetry: reload);
        }
        final items = snap.data!;
        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            padding: widget.padding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (widget.header != null) widget.header!,
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      widget.emptyText,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).hintColor),
                    ),
                  ),
                ),
              for (final item in items) widget.itemBuilder(context, item, reload),
            ],
          ),
        );
      },
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 32, color: kInkMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kInkSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    ),
  );
}

/// Status pendaftaran / publikasi / moderasi: titik status + teks tenang.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, this.label, {super.key});
  final String status;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StatusDot(status),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: OnForest.of(context) ? kOnForestMuted : kInkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ],
    ),
  );
}

/// Kisi dua kolom untuk [StatTile]. Tinggi tiap baris mengikuti isinya,
/// sehingga tidak terpotong saat ukuran huruf sistem diperbesar.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < children.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 12),
              Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
            ],
          ),
        ),
      ],
    ],
  );
}

/// Kartu angka: label, angka besar, tanpa ikon hiasan.
class StatTile extends StatelessWidget {
  const StatTile(this.label, this.value, {super.key});
  final String label;
  final Object value;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: kInk, fontFeatures: kTabular, height: 1.1),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: kInkSecondary, fontSize: 13)),
        ],
      ),
    ),
  );
}

/// Batang bertumpuk per status + legenda jumlah. Hijau untuk yang selesai,
/// amber untuk yang menunggu, sisanya netral.
class StatusBreakdown extends StatelessWidget {
  const StatusBreakdown({super.key, this.title, required this.counts, required this.labels});
  final String? title;
  final Map<String, int> counts;
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    final filled = [
      for (final e in counts.entries)
        if (e.value > 0) e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                title!,
                style: const TextStyle(color: kInk, fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '$total total',
              style: const TextStyle(color: kInkMuted, fontSize: 12, fontFeatures: kTabular),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? const ColoredBox(color: kRaised, child: SizedBox.expand())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, e) in filled.indexed) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: e.value,
                          child: ColoredBox(color: statusColor(e.key)),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final e in counts.entries)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusDot(e.key),
                  const SizedBox(width: 8),
                  Text(labels[e.key] ?? e.key, style: const TextStyle(color: kInkSecondary, fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    '${e.value}',
                    style: const TextStyle(
                      color: kInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      fontFeatures: kTabular,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Menampilkan galat validasi per-field dari server pada form.
String? fieldError(ApiException? e, String field) => e?.errors[field]?.first;

Future<String?> askText(BuildContext context, String title, {String hint = ''}) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLines: 3,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Kirim')),
      ],
    ),
  );
}

Future<bool> confirm(BuildContext context, String message) async =>
    (await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya')),
        ],
      ),
    )) ??
    false;
