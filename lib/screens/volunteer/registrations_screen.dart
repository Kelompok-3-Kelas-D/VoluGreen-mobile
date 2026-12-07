import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import '../explore/activity_detail_screen.dart';
import 'register_form_screen.dart';
import 'volunteer_ui.dart';

/// Modul 3: the volunteer's registrations dashboard — personal summary,
/// search, status filter, detail sheet, edit, and cancellation.
class RegistrationsScreen extends StatefulWidget {
  const RegistrationsScreen({super.key, this.active = true, this.onExploreTap});

  /// Whether the tab is visible; data reloads every time the tab is reopened.
  final bool active;

  /// Optional callback that switches the shell to the Explore tab.
  final VoidCallback? onExploreTap;

  @override
  State<RegistrationsScreen> createState() => _RegistrationsScreenState();
}

class _RegistrationsScreenState extends State<RegistrationsScreen> {
  /// Status filter options as (API code, Indonesian label); `''` means all.
  static const _filters = [
    ('', 'Semua'),
    ('PENDING', 'Menunggu'),
    ('ACCEPTED', 'Diterima'),
    ('COMPLETED', 'Selesai'),
    ('ABSENT', 'Tidak Hadir'),
    ('CANCELLED', 'Dibatalkan'),
    ('REJECTED', 'Ditolak'),
  ];

  final _searchQuery = TextEditingController();
  String _status = '';
  late Future<List<Registration>> _future = _load();

  // Personal summary counts, refreshed whenever the unfiltered list loads.
  int? _summaryPending;
  int? _summaryAccepted;
  int? _summaryCompleted;
  int? _summaryTotal;

  @override
  void initState() {
    super.initState();
    _searchQuery.addListener(_onSearchChanged);
  }

  void _onSearchChanged() => setState(() {});

  @override
  void didUpdateWidget(covariant RegistrationsScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _reload();
  }

  @override
  void dispose() {
    _searchQuery.removeListener(_onSearchChanged);
    _searchQuery.dispose();
    super.dispose();
  }

  /// Updates the cached hero summary counts from a full (unfiltered) list.
  void _applySummary(List<Registration> all) {
    if (!mounted) return;
    int count(String code) => all.where((r) => r.status.toUpperCase() == code).length;
    setState(() {
      _summaryPending = count('PENDING');
      _summaryAccepted = count('ACCEPTED');
      _summaryCompleted = count('COMPLETED');
      _summaryTotal = all.length;
    });
  }

  /// Refreshes hero counts in the background when a mutation occurs under a status filter.
  Future<void> _refreshSummaryQuietly() async {
    try {
      final res = await context.read<ApiClient>().get('volunteer/registrations/') as List;
      _applySummary([for (final r in res) Registration.fromJson(r as Map<String, dynamic>)]);
    } catch (_) {}
  }

  /// Fetches `GET volunteer/registrations/?status=<_status>` and, for the
  /// unfiltered list, updates the summary counts shown in the hero banner.
  Future<List<Registration>> _load() async {
    final status = _status;
    final res = await context.read<ApiClient>().get('volunteer/registrations/', query: {'status': status}) as List;
    final items = [for (final r in res) Registration.fromJson(r as Map<String, dynamic>)];
    if (status.isEmpty) _applySummary(items);
    return items;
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

  void _setStatus(String status) {
    if (status == _status) return;
    _status = status;
    _reload();
  }

  void _resetFilters() {
    _searchQuery.clear();
    if (_status.isNotEmpty) {
      _setStatus('');
    }
  }

  /// Client-side search over the loaded items.
  List<Registration> _applySearch(List<Registration> items) {
    final q = _searchQuery.text.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where((r) => [r.kegiatanNama, r.lokasi, r.motivasi, r.pesanPenyelenggara]
            .any((field) => field.toLowerCase().contains(q)))
        .toList();
  }

  // ---------------------------------------------------------------- actions

  Future<void> _openActivity(Registration reg) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => ActivityDetailScreen(id: reg.kegiatanId)));
    if (mounted) _reload();
  }

  Future<void> _edit(Registration reg) async {
    final changed = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => RegisterFormScreen(existing: reg)));
    if (changed == true && mounted) {
      if (_status.isNotEmpty) _refreshSummaryQuietly();
      _reload();
    }
  }

  Future<void> _cancel(Registration reg) async {
    final cancelled = await showVgSheet<bool>(context, (_) => _CancelRegistrationSheet(reg: reg));
    if (cancelled != true || !mounted) return;
    showSnack(context, 'Pendaftaran berhasil dibatalkan.');
    if (_status.isNotEmpty) _refreshSummaryQuietly();
    _reload();
  }

  /// Opens the detail sheet, then runs the action chosen inside it (if any).
  Future<void> _openDetail(Registration reg) async {
    final action = await showVgSheet<(_DetailAction, Registration)>(
        context, (_) => _RegistrationDetailSheet(initial: reg));
    if (action == null || !mounted) return;
    final (kind, latest) = action;
    switch (kind) {
      case _DetailAction.activity:
        await _openActivity(latest);
      case _DetailAction.edit:
        await _edit(latest);
      case _DetailAction.cancel:
        await _cancel(latest);
    }
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Relawan';
    return RefreshIndicator(
      color: VgColors.forest,
      onRefresh: _reload,
      child: FutureBuilder<List<Registration>>(
        future: _future,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _buildHero(name),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 12),
              _buildFilterPills(),
              const SizedBox(height: 14),
              ..._buildBody(snap, loading),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHero(String name) {
    String show(int? v) => v == null ? '–' : '$v';
    final total = _summaryTotal;
    return VgHeroBanner(
      eyebrow: 'ALUR RELAWAN',
      title: 'Halo, $name!',
      subtitle: 'Pantau status konfirmasi, jadwal kegiatan, dan kesiapan aksimu.',
      trailing: total == null
          ? null
          : Text('$total pendaftaran',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.75))),
      bottom: VgHeroStatStrip(items: [
        (show(_summaryPending), 'Menunggu'),
        (show(_summaryAccepted), 'Diterima'),
        (show(_summaryCompleted), 'Selesai'),
      ]),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchQuery,
      textInputAction: TextInputAction.search,
      decoration: vgInputDecoration(
        hint: 'Cari nama kegiatan atau lokasi...',
        icon: Icons.search_rounded,
        suffixIcon: _searchQuery.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close_rounded, size: 20, color: VgColors.muted),
                onPressed: _searchQuery.clear,
              ),
      ),
    );
  }

  Widget _buildFilterPills() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (code, label) = _filters[i];
          final selected = _status == code;
          return Material(
            color: selected ? VgColors.forest : VgColors.surface,
            shape: StadiumBorder(side: BorderSide(color: selected ? VgColors.forest : VgColors.line)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => _setStatus(code),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (selected) ...[
                      const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                      const SizedBox(width: 5),
                    ],
                    Text(label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : VgColors.inkBody,
                        )),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Loading, error, empty, or list content below the toolbar.
  List<Widget> _buildBody(AsyncSnapshot<List<Registration>> snap, bool loading) {
    final data = snap.data;
    if (loading && data == null) {
      return const [VgLoadingBlock(message: 'Memuat daftar pendaftaranmu...')];
    }
    if (!loading && snap.hasError) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: ErrorState(message: '${snap.error}', onRetry: _reload),
        ),
      ];
    }
    final all = data ?? const <Registration>[];
    final items = _applySearch(all);
    final filtered = _status.isNotEmpty || _searchQuery.text.trim().isNotEmpty;
    return [
      if (loading) ...[const VgRefreshBar(), const SizedBox(height: 12)],
      if (items.isEmpty)
        filtered
            ? VgEmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'Tidak ada pendaftaran yang cocok',
                message: 'Coba ubah kata kunci pencarian atau pilih status lain.',
                action: VgPillButton(
                    label: 'Reset Filter',
                    icon: Icons.restart_alt_rounded,
                    tone: VgPillTone.mint,
                    onPressed: _resetFilters),
              )
            : VgEmptyState(
                icon: Icons.assignment_outlined,
                title: 'Belum ada pendaftaran',
                message: 'Temukan aksi lingkungan di sekitarmu dan daftar sebagai relawan pertamamu.',
                action: widget.onExploreTap == null
                    ? null
                    : VgPrimaryCtaButton(
                        label: 'Jelajahi Kegiatan',
                        fullWidth: false,
                        onPressed: widget.onExploreTap,
                      ),
              )
      else ...[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text('${items.length} pendaftaran ditampilkan', style: VgText.metaLabel),
        ),
        for (final reg in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _RegistrationCard(
              reg: reg,
              onDetail: () => _openDetail(reg),
              onActivity: () => _openActivity(reg),
              onEdit: () => _edit(reg),
              onCancel: () => _cancel(reg),
            ),
          ),
      ],
    ];
  }
}

// ---------------------------------------------------------------- card

/// Summary card for one registration with status journey and quick actions.
class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard({
    required this.reg,
    required this.onDetail,
    required this.onActivity,
    required this.onEdit,
    required this.onCancel,
  });

  final Registration reg;
  final VoidCallback onDetail;
  final VoidCallback onActivity;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return VgSurfaceCard(
      onTap: onDetail,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(reg.kegiatanNama, style: VgText.cardTitle)),
          const SizedBox(width: 10),
          VgStatusBadge(status: reg.status, label: reg.statusLabel),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 6, children: [
          VgMetaItem(icon: Icons.calendar_today_rounded, text: formatDate(reg.tanggalMulai)),
          if (reg.lokasi.isNotEmpty) VgMetaItem(icon: Icons.place_outlined, text: reg.lokasi),
        ]),
        const SizedBox(height: 16),
        VgStatusStepper(status: reg.status),
        const SizedBox(height: 16),
        VgDetailBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('MOTIVASI', style: VgText.metaLabel),
            const SizedBox(height: 3),
            Text(reg.motivasi.isEmpty ? '-' : reg.motivasi,
                maxLines: 2, overflow: TextOverflow.ellipsis, style: VgText.body),
            const SizedBox(height: 10),
            Wrap(spacing: 14, runSpacing: 6, children: [
              VgMetaItem(icon: Icons.phone_in_talk_outlined, text: 'Kontak darurat: ${reg.kontakDarurat}'),
              if (reg.jamKontribusi > 0)
                VgMetaItem(icon: Icons.schedule_rounded, text: '${reg.jamKontribusi} jam kontribusi'),
            ]),
          ]),
        ),
        if (reg.pesanPenyelenggara.isNotEmpty) ...[
          const SizedBox(height: 10),
          VgCallout(
            tone: VgTone.gold,
            icon: Icons.campaign_rounded,
            title: 'PESAN PENYELENGGARA',
            message: reg.pesanPenyelenggara,
          ),
        ],
        if (reg.alasanPembatalan.isNotEmpty) ...[
          const SizedBox(height: 10),
          VgCallout(
            tone: VgTone.neutral,
            icon: Icons.info_outline_rounded,
            title: 'ALASAN PEMBATALAN',
            message: reg.alasanPembatalan,
          ),
        ],
        const SizedBox(height: 14),
        const Divider(height: 1, color: VgColors.line),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          VgPillButton(label: 'Detail', icon: Icons.visibility_outlined, onPressed: onDetail),
          VgPillButton(label: 'Kegiatan', icon: Icons.open_in_new_rounded, onPressed: onActivity),
          if (reg.bisaDiubah)
            VgPillButton(label: 'Ubah', icon: Icons.edit_outlined, tone: VgPillTone.mint, onPressed: onEdit),
          if (reg.bisaDibatalkan)
            VgPillButton(
                label: 'Batalkan', icon: Icons.close_rounded, tone: VgPillTone.danger, onPressed: onCancel),
        ]),
      ]),
    );
  }
}

// ---------------------------------------------------------------- detail sheet

/// Actions the detail sheet can hand back to the dashboard.
enum _DetailAction { activity, edit, cancel }

/// Full registration detail. Shows [initial] immediately, then refreshes it
/// from `GET volunteer/registrations/<id>/`. Pops with the chosen action and
/// the most recent registration data.
class _RegistrationDetailSheet extends StatefulWidget {
  const _RegistrationDetailSheet({required this.initial});

  final Registration initial;

  @override
  State<_RegistrationDetailSheet> createState() => _RegistrationDetailSheetState();
}

class _RegistrationDetailSheetState extends State<_RegistrationDetailSheet> {
  late Registration _reg = widget.initial;
  bool _refreshing = true;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Loads the latest record; the response may be wrapped in `{"data": {...}}`.
  Future<void> _refresh() async {
    try {
      final res = await context.read<ApiClient>().get('volunteer/registrations/${widget.initial.id}/')
          as Map<String, dynamic>;
      final data = res['data'] is Map<String, dynamic> ? res['data'] as Map<String, dynamic> : res;
      final latest = Registration.fromJson(data);
      if (mounted) setState(() => _reg = latest);
    } on ApiException catch (e) {
      if (mounted) setState(() => _refreshError = e.message);
    } on Object {
      // Keep showing the initial data if the response has an unexpected shape.
      if (mounted) setState(() => _refreshError = 'Data terbaru belum dapat dimuat.');
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  void _pick(_DetailAction action) => Navigator.pop(context, (action, _reg));

  @override
  Widget build(BuildContext context) {
    final r = _reg;
    final refreshError = _refreshError;
    return VgSheetFrame(children: [
      VgSheetHeader(
        eyebrow: 'DETAIL PENDAFTARAN',
        icon: Icons.assignment_outlined,
        title: r.kegiatanNama,
        trailing: VgStatusBadge(status: r.status, label: r.statusLabel),
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        VgMetaItem(icon: Icons.calendar_today_rounded, text: formatDate(r.tanggalMulai)),
        if (r.lokasi.isNotEmpty) VgMetaItem(icon: Icons.place_outlined, text: r.lokasi),
      ]),
      const SizedBox(height: 14),
      if (_refreshing) ...[const VgRefreshBar(), const SizedBox(height: 14)],
      if (refreshError != null) ...[
        Text(refreshError, style: VgText.meta.copyWith(color: VgColors.danger)),
        const SizedBox(height: 10),
      ],
      VgStatusStepper(status: r.status),
      const SizedBox(height: 18),
      VgDetailBox(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          VgKeyValue(label: 'MOTIVASI', value: r.motivasi.isEmpty ? '-' : r.motivasi),
          const SizedBox(height: 12),
          VgKeyValue(label: 'KONTAK DARURAT', value: r.kontakDarurat.isEmpty ? '-' : r.kontakDarurat),
          const SizedBox(height: 12),
          VgKeyValue(
              label: 'PENGALAMAN RELEVAN', value: r.pengalaman.isEmpty ? 'Belum dicantumkan' : r.pengalaman),
          const SizedBox(height: 12),
          VgKeyValue(
              label: 'KEBUTUHAN KHUSUS', value: r.kebutuhanKhusus.isEmpty ? 'Tidak ada' : r.kebutuhanKhusus),
          if (r.jamKontribusi > 0) ...[
            const SizedBox(height: 12),
            VgKeyValue(label: 'JAM KONTRIBUSI', value: '${r.jamKontribusi} jam'),
          ],
        ]),
      ),
      if (r.pesanPenyelenggara.isNotEmpty) ...[
        const SizedBox(height: 10),
        VgCallout(
            tone: VgTone.gold,
            icon: Icons.campaign_rounded,
            title: 'PESAN PENYELENGGARA',
            message: r.pesanPenyelenggara),
      ],
      if (r.alasanPembatalan.isNotEmpty) ...[
        const SizedBox(height: 10),
        VgCallout(
            tone: VgTone.neutral,
            icon: Icons.info_outline_rounded,
            title: 'ALASAN PEMBATALAN',
            message: r.alasanPembatalan),
      ],
      if (r.catatanDampak.isNotEmpty) ...[
        const SizedBox(height: 10),
        VgCallout(
            tone: VgTone.gold, icon: Icons.forest_rounded, title: 'DAMPAK KEGIATAN', message: r.catatanDampak),
      ],
      if (r.refleksi.isNotEmpty) ...[
        const SizedBox(height: 10),
        VgCallout(
            tone: VgTone.mint, icon: Icons.format_quote_rounded, title: 'REFLEKSI PRIBADIMU', message: r.refleksi),
      ],
      const SizedBox(height: 20),
      Wrap(spacing: 8, runSpacing: 8, children: [
        VgPillButton(
            label: 'Lihat Kegiatan',
            icon: Icons.open_in_new_rounded,
            tone: VgPillTone.forest,
            onPressed: () => _pick(_DetailAction.activity)),
        if (r.bisaDiubah)
          VgPillButton(
              label: 'Ubah',
              icon: Icons.edit_outlined,
              tone: VgPillTone.mint,
              onPressed: () => _pick(_DetailAction.edit)),
        if (r.bisaDibatalkan)
          VgPillButton(
              label: 'Batalkan',
              icon: Icons.close_rounded,
              tone: VgPillTone.danger,
              onPressed: () => _pick(_DetailAction.cancel)),
      ]),
    ]);
  }
}

// ---------------------------------------------------------------- cancel sheet

/// Cancellation form. Validates the reason locally (min. 5 characters), sends
/// `POST volunteer/registrations/<id>/cancel/`, keeps server errors inline
/// without losing the typed reason, and pops `true` on success.
class _CancelRegistrationSheet extends StatefulWidget {
  const _CancelRegistrationSheet({required this.reg});

  final Registration reg;

  @override
  State<_CancelRegistrationSheet> createState() => _CancelRegistrationSheetState();
}

class _CancelRegistrationSheetState extends State<_CancelRegistrationSheet> {
  static const _minLength = 5;

  final _reason = TextEditingController();
  bool _busy = false;
  String? _localError;
  ApiException? _err;

  @override
  void initState() {
    super.initState();
    _reason.addListener(_onChanged);
  }

  void _onChanged() => setState(() => _localError = null);

  @override
  void dispose() {
    _reason.removeListener(_onChanged);
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _reason.text.trim();
    if (text.length < _minLength) {
      setState(() => _localError = 'Alasan pembatalan minimal $_minLength karakter.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await context
          .read<ApiClient>()
          .post('volunteer/registrations/${widget.reg.id}/cancel/', {'alasan_pembatalan': text});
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
    final fieldErr = _localError ?? fieldError(err, 'alasan_pembatalan');
    final generalErr = err == null ? null : (fieldError(err, '__all__') ?? (err.errors.isEmpty ? err.message : null));
    return VgSheetFrame(children: [
      VgSheetHeader(
        eyebrow: 'KONFIRMASI PEMBATALAN',
        icon: Icons.warning_amber_rounded,
        color: VgColors.danger,
        title: 'Batalkan Pendaftaran',
        subtitle: widget.reg.kegiatanNama,
      ),
      const SizedBox(height: 16),
      const VgCallout(
        tone: VgTone.danger,
        icon: Icons.volunteer_activism_outlined,
        title: 'SEBELUM MEMBATALKAN',
        message: 'Membatalkan pendaftaran akan membuka kembali kuotamu untuk relawan lain. '
            'Tuliskan alasan yang jelas agar penyelenggara dapat menyesuaikan rencananya.',
      ),
      const SizedBox(height: 16),
      VgFieldLabel(
        'Alasan pembatalan',
        isRequired: true,
        trailing: VgMinLengthBadge(length: _reason.text.trim().length, minimum: _minLength),
      ),
      TextField(
        controller: _reason,
        maxLines: 4,
        minLines: 3,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: vgInputDecoration(
          hint: 'Contoh: Ada jadwal kuliah pengganti di waktu yang sama.',
          errorText: fieldErr,
        ),
      ),
      if (generalErr != null) ...[
        const SizedBox(height: 10),
        Text(generalErr, style: VgText.meta.copyWith(color: VgColors.danger)),
      ],
      const SizedBox(height: 20),
      Row(children: [
        Expanded(
          child: VgPillButton(
              label: 'Kembali', onPressed: _busy ? null : () => Navigator.pop(context, false)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: VgColors.danger,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              minimumSize: const Size(0, 44),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            icon: _busy
                ? const SizedBox(
                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.close_rounded, size: 18),
            label: const Text('Ya, Batalkan'),
          ),
        ),
      ]),
    ]);
  }
}
