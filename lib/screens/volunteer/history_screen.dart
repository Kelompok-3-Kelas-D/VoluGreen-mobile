import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import '../explore/activity_detail_screen.dart';
import 'volunteer_ui.dart';

/// Modul 3: participation history, impact metrics, and volunteer reflections.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.active = true, this.onExploreTap});

  /// Whether the tab is visible; data reloads every time the tab is reopened.
  final bool active;

  /// Optional callback that switches the shell to the Explore tab.
  final VoidCallback? onExploreTap;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

/// Immutable result of `GET volunteer/history/`, so metrics and cards always
/// render from the same response.
class _HistoryPayload {
  const _HistoryPayload({required this.totalActivities, required this.totalHours, required this.items});

  final int totalActivities;
  final int totalHours;
  final List<Registration> items;
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<_HistoryPayload> _future = _load();

  @override
  void didUpdateWidget(covariant HistoryScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _reload();
  }

  /// Fetches the completed participations and the aggregate impact metrics.
  Future<_HistoryPayload> _load() async {
    final res = await context.read<ApiClient>().get('volunteer/history/') as Map<String, dynamic>;
    return _HistoryPayload(
      totalActivities: (res['total_kegiatan_diikuti'] as num?)?.toInt() ?? 0,
      totalHours: (res['total_jam_kontribusi'] as num?)?.toInt() ?? 0,
      items: [
        for (final r in (res['riwayat'] as List? ?? const [])) Registration.fromJson(r as Map<String, dynamic>)
      ],
    );
  }

  /// Starts a fresh load and completes when it finishes (for pull-to-refresh).
  Future<void> _reload() async {
    final next = _load();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {
      // The error is rendered by the FutureBuilder.
    }
  }

  /// Opens the reflection sheet and reloads after a successful save.
  Future<void> _reflect(Registration r) async {
    final saved = await showVgSheet<bool>(context, (_) => _ReflectionSheet(reg: r));
    if (saved != true || !mounted) return;
    showSnack(context, 'Refleksi partisipasi tersimpan.');
    _reload();
  }

  Future<void> _openActivity(Registration r) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityDetailScreen(id: r.kegiatanId)));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: VgColors.forest,
      onRefresh: _reload,
      child: FutureBuilder<_HistoryPayload>(
        future: _future,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          final data = snap.data;
          final List<Widget> children;
          if (loading && data == null) {
            children = const [VgLoadingBlock(message: 'Memuat jejak dampakmu...')];
          } else if (!loading && snap.hasError) {
            children = [
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: ErrorState(message: '${snap.error}', onRetry: _reload),
              ),
            ];
          } else {
            final p = data!;
            children = [
              if (loading) ...[const VgRefreshBar(), const SizedBox(height: 12)],
              _ImpactHero(totalActivities: p.totalActivities, totalHours: p.totalHours),
              const SizedBox(height: 14),
              const VgCallout(
                tone: VgTone.gold,
                icon: Icons.wb_sunny_outlined,
                title: 'SETIAP AKSI BERARTI',
                message: 'Setiap aksi yang kamu selesaikan dicatat bersama jam kontribusi, '
                    'catatan dampak dari penyelenggara, dan refleksi pribadimu.',
              ),
              const SizedBox(height: 22),
              Row(children: [
                const Expanded(child: Text('Kegiatan yang telah diselesaikan', style: VgText.sectionTitle)),
                if (p.items.isNotEmpty) Text('${p.items.length} kegiatan', style: VgText.metaLabel),
              ]),
              const SizedBox(height: 12),
              if (p.items.isEmpty)
                VgEmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Jejak hijaumu dimulai di sini',
                  message: 'Kegiatan yang selesai kamu ikuti akan tampil di sini beserta dampak dan refleksimu.',
                  action: widget.onExploreTap == null
                      ? null
                      : VgPrimaryCtaButton(
                          label: 'Cari Aksi Pertama',
                          fullWidth: false,
                          onPressed: widget.onExploreTap,
                        ),
                )
              else
                for (final r in p.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _HistoryCard(
                      reg: r,
                      onReflect: () => _reflect(r),
                      onActivity: () => _openActivity(r),
                    ),
                  ),
            ];
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: children,
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- impact hero

/// Hero banner with a milestone badge and the two headline impact metrics.
class _ImpactHero extends StatelessWidget {
  const _ImpactHero({required this.totalActivities, required this.totalHours});

  final int totalActivities;
  final int totalHours;

  /// Purely visual milestone based on completed activities.
  (String, IconData) get _milestone {
    if (totalActivities >= 6) return ('Pahlawan Lestari', Icons.workspace_premium_rounded);
    if (totalActivities >= 3) return ('Penjaga Bumi', Icons.park_rounded);
    if (totalActivities >= 1) return ('Tunas Hijau', Icons.eco_rounded);
    return ('Langkah Awal Hijau', Icons.spa_outlined);
  }

  @override
  Widget build(BuildContext context) {
    final (title, icon) = _milestone;
    return VgHeroBanner(
      eyebrow: 'JEJAK DAMPAK RELAWAN',
      eyebrowIcon: Icons.forest_rounded,
      title: title,
      subtitle: totalActivities == 0
          ? 'Selesaikan aksi pertamamu dan mulai tumbuhkan jejak hijau.'
          : 'Terima kasih telah merawat bumi bersama komunitas VoluGreen.',
      trailing: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: VgColors.sunlightGold,
          border: Border.all(color: VgColors.goldSoft, width: 3),
        ),
        child: Icon(icon, size: 22, color: VgColors.forest),
      ),
      bottom: Row(children: [
        Expanded(
            child: _MetricTile(icon: Icons.eco_rounded, value: '$totalActivities', label: 'Kegiatan selesai')),
        const SizedBox(width: 10),
        Expanded(child: _MetricTile(icon: Icons.schedule_rounded, value: '$totalHours', label: 'Jam kontribusi')),
      ]),
    );
  }
}

/// Glass metric tile used inside [_ImpactHero].
class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(shape: BoxShape.circle, color: VgColors.sunlightGold.withValues(alpha: 0.18)),
          child: Icon(icon, size: 18, color: VgColors.sunlightGold),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: VgText.metric.copyWith(color: Colors.white)),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.72))),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- history card

/// Card for one completed participation: impact note and personal reflection.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.reg, required this.onReflect, required this.onActivity});

  final Registration reg;
  final VoidCallback onReflect;
  final VoidCallback onActivity;

  @override
  Widget build(BuildContext context) {
    final r = reg;
    return VgSurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(r.kegiatanNama, style: VgText.cardTitle)),
          const SizedBox(width: 10),
          VgStatusBadge(status: 'COMPLETED', label: r.statusLabel.isNotEmpty ? r.statusLabel : 'Selesai'),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 6, children: [
          VgMetaItem(icon: Icons.calendar_today_rounded, text: formatDate(r.tanggalMulai)),
          if (r.lokasi.isNotEmpty) VgMetaItem(icon: Icons.place_outlined, text: r.lokasi),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: VgColors.mintBorder, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.workspace_premium_rounded, size: 16, color: VgColors.forest),
            const SizedBox(width: 6),
            Text('${r.jamKontribusi} jam kontribusi',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: VgColors.forest)),
          ]),
        ),
        if (r.catatanDampak.isNotEmpty) ...[
          const SizedBox(height: 12),
          VgCallout(
              tone: VgTone.gold, icon: Icons.forest_rounded, title: 'DAMPAK KEGIATAN', message: r.catatanDampak),
        ],
        const SizedBox(height: 12),
        if (r.refleksi.isNotEmpty)
          VgDetailBox(
            accentColor: VgColors.forest,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.format_quote_rounded, size: 18, color: VgColors.forest),
                SizedBox(width: 6),
                Text('REFLEKSI PRIBADIMU', style: VgText.metaLabel),
              ]),
              const SizedBox(height: 6),
              Text(r.refleksi, style: VgText.body.copyWith(fontStyle: FontStyle.italic)),
            ]),
          )
        else
          VgDetailBox(
            tone: VgTone.neutral,
            child: Row(children: [
              const Icon(Icons.rate_review_outlined, size: 20, color: VgColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Bagaimana pengalamanmu? Abadikan kesan dan pelajaran dari aksi ini.',
                    style: VgText.meta.copyWith(fontSize: 13.5)),
              ),
            ]),
          ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: VgColors.line),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (r.refleksi.isEmpty)
            VgPillButton(
                label: 'Tulis Refleksi',
                icon: Icons.rate_review_outlined,
                tone: VgPillTone.forest,
                onPressed: onReflect)
          else
            VgPillButton(
                label: 'Ubah Refleksi', icon: Icons.edit_outlined, tone: VgPillTone.mint, onPressed: onReflect),
          VgPillButton(label: 'Lihat Kegiatan', icon: Icons.open_in_new_rounded, onPressed: onActivity),
        ]),
      ]),
    );
  }
}

// ---------------------------------------------------------------- reflection sheet

/// Write/edit reflection form. Validates locally (min. 5 characters), sends
/// `POST volunteer/registrations/<id>/reflection/`, keeps server errors inline
/// without losing the text, and pops `true` on success.
class _ReflectionSheet extends StatefulWidget {
  const _ReflectionSheet({required this.reg});

  final Registration reg;

  @override
  State<_ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends State<_ReflectionSheet> {
  static const _minLength = 5;

  late final _text = TextEditingController(text: widget.reg.refleksi);
  bool _busy = false;
  String? _localError;
  ApiException? _err;

  @override
  void initState() {
    super.initState();
    _text.addListener(_onChanged);
  }

  void _onChanged() => setState(() => _localError = null);

  @override
  void dispose() {
    _text.removeListener(_onChanged);
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _text.text.trim();
    if (text.length < _minLength) {
      setState(() => _localError = 'Refleksi minimal $_minLength karakter.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await context
          .read<ApiClient>()
          .post('volunteer/registrations/${widget.reg.id}/reflection/', {'refleksi_relawan': text});
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _err = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final err = _err;
    final fieldErr = _localError ?? fieldError(err, 'refleksi_relawan');
    final generalErr = err == null ? null : (fieldError(err, '__all__') ?? (err.errors.isEmpty ? err.message : null));
    final isNew = widget.reg.refleksi.isEmpty;
    return VgSheetFrame(children: [
      VgSheetHeader(
        eyebrow: 'JURNAL PARTISIPASI',
        icon: Icons.auto_stories_outlined,
        title: isNew ? 'Tulis Refleksi Relawan' : 'Perbarui Refleksi Relawan',
        subtitle: widget.reg.kegiatanNama,
      ),
      const SizedBox(height: 16),
      VgFieldLabel(
        'Kesan & refleksi setelah mengikuti kegiatan',
        isRequired: true,
        trailing: VgMinLengthBadge(length: _text.text.trim().length, minimum: _minLength),
      ),
      TextField(
        controller: _text,
        maxLines: 5,
        minLines: 4,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: vgInputDecoration(
          hint: 'Ceritakan pengalamanmu, hal yang kamu pelajari, dan dampak yang kamu rasakan...',
          errorText: fieldErr,
        ),
      ),
      if (generalErr != null) ...[
        const SizedBox(height: 10),
        Text(generalErr, style: VgText.meta.copyWith(color: VgColors.danger)),
      ],
      const SizedBox(height: 20),
      VgPrimaryCtaButton(
        label: 'Simpan Refleksi',
        icon: Icons.check_rounded,
        busy: _busy,
        onPressed: _busy ? null : _submit,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context, false),
        style: TextButton.styleFrom(foregroundColor: VgColors.muted),
        child: const Text('Batal'),
      ),
    ]);
  }
}
