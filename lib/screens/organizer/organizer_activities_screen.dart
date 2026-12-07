import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'activity_form_screen.dart';
import 'applications_screen.dart';
import 'impact_screen.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';

/// Modul 4: daftar kegiatan milik penyelenggara (filter status, cari nama/lokasi)
/// + aksi per kartu: edit draft, hapus draft, pendaftar, dampak.
class OrganizerActivitiesScreen extends StatefulWidget {
  const OrganizerActivitiesScreen({super.key, required this.active, this.onChanged});

  final bool active;

  final VoidCallback? onChanged;

  @override
  State<OrganizerActivitiesScreen> createState() => OrganizerActivitiesScreenState();
}

class OrganizerActivitiesScreenState extends State<OrganizerActivitiesScreen> {
  late final _service = OrganizerService.of(context);
  late Future<List<Activity>> _future = _service.activities();
  final _search = TextEditingController();
  String _query = '';
  String? _filter;

  static const _filters = <String?, String>{
    null: 'Semua',
    ActivityStatus.draft: 'Menunggu tinjauan',
    ActivityStatus.published: 'Terbit',
    ActivityStatus.archived: 'Diarsipkan',
  };

  Future<void> reload() async {
    final next = _service.activities();
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant OrganizerActivitiesScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Activity a) {
    if (_filter != null && a.status != _filter) return false;
    if (_query.isEmpty) return true;
    return '${a.nama} ${a.namaLokasi} ${a.kota} ${a.kategori}'.toLowerCase().contains(_query);
  }

  Future<void> _changed() async {
    widget.onChanged?.call();
    await reload();
  }

  Future<void> _edit(Activity a) async {
    Activity fresh;
    try {
      fresh = await _service.activity(a.id);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
      await _changed();
      return;
    }
    if (!mounted) return;
    if (!fresh.isDraft) {
      showSnack(context, 'Kegiatan ini sudah ditinjau admin dan tidak dapat diedit lagi', error: true);
      await _changed();
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityFormScreen(existing: fresh)));
    if (mounted) await _changed();
  }

  Future<void> _delete(Activity a) async {
    if (!await confirm(context, 'Hapus draft kegiatan ini?') || !mounted) return;
    await guarded(context, () async {
      await _service.deleteActivity(a.id);
    }, success: 'Draft dihapus');
    if (mounted) await _changed();
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) await _changed();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            children: [
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Cari kegiatan…',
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
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final f in _filters.entries)
                      ChoiceChip(
                        label: Text(f.value),
                        selected: _filter == f.key,
                        onSelected: (_) => setState(() => _filter = f.key),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Activity>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) return ErrorState(message: '${snap.error}', onRetry: reload);
              final all = snap.data!;
              final items = all.where(_matches).toList();
              final emptyText = all.isEmpty
                  ? 'Belum ada kegiatan.\nAjukan kegiatan pertamamu dengan tombol di bawah.'
                  : _query.isNotEmpty
                  ? 'Tidak ada hasil untuk "$_query".'
                  : 'Tidak ada kegiatan pada status ini';
              return RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${items.length} kegiatan', style: Theme.of(context).textTheme.labelMedium),
                    ),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Text(
                            emptyText,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).hintColor),
                          ),
                        ),
                      ),
                    for (final a in items)
                      _OrganizerActivityCard(
                        activity: a,
                        onEdit: () => _edit(a),
                        onDelete: () => _delete(a),
                        onApplications: () => _open(ApplicationsScreen(activity: a)),
                        onImpact: () => _open(ImpactScreen(activity: a)),
                      ),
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

class _OrganizerActivityCard extends StatelessWidget {
  const _OrganizerActivityCard({
    required this.activity,
    required this.onEdit,
    required this.onDelete,
    required this.onApplications,
    required this.onImpact,
  });
  final Activity activity;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onApplications;
  final VoidCallback onImpact;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    final impact = a.impact;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ilustrasi kegiatan menjadi latar judul dan status.
          ActivityCover(
            kategori: a.kategori,
            id: a.id,
            height: 164,
            scrim: true,
            child: OnForest(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CoverPill(a.kategori, icon: Icons.eco_rounded, color: kForest),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      a.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.4,
                      ),
                    ),
                    StatusChip(a.status, a.statusLabel),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Meta(Icons.event_outlined, formatDate(a.tanggalMulai)),
                _Meta(Icons.place_outlined, '${a.namaLokasi}, ${a.kota}'),
                _Meta(
                  Icons.groups_outlined,
                  'Kuota ${a.kuota} · ${a.jumlahPendaftar} pendaftar'
                  '${a.pendaftarMenunggu > 0 ? ' (${a.pendaftarMenunggu} menunggu)' : ''}',
                ),
                if (impact != null) _Meta(Icons.eco_outlined, 'Dampak: ${impact.summaryLine}'),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: [
                    if (a.isDraft) ...[
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Edit'),
                        onPressed: onEdit,
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Hapus'),
                        onPressed: onDelete,
                      ),
                    ],
                    if (a.isPublished)
                      TextButton.icon(
                        icon: const Icon(Icons.groups, size: 18),
                        label: const Text('Pendaftar'),
                        onPressed: onApplications,
                      ),
                    if (a.bisaCatatDampak)
                      TextButton.icon(
                        icon: const Icon(Icons.eco, size: 18),
                        label: Text(a.dampak == null ? 'Catat dampak' : 'Lihat dampak'),
                        onPressed: onImpact,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris keterangan dengan ikon kecil.
class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: kInkMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 13, color: kInkSecondary)),
        ),
      ],
    ),
  );
}
