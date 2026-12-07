import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/device_location.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'activity_detail_screen.dart';
import 'bookmarks_screen.dart';

/// Modul 2: pencarian + filter kegiatan, tampilan daftar atau peta OpenStreetMap.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.guest = false});

  /// Tamu tidak login: hanya melihat, tanpa arsip/pendaftaran.
  final bool guest;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  String _periode = 'upcoming';
  int? _category;
  String? _city;
  DateTime? _from;
  DateTime? _until;
  bool _map = false;

  /// Posisi perangkat saat filter "Terdekat" aktif.
  Position? _here;
  bool _locating = false;
  List<Category> _categories = [];
  List<String> _cities = [];
  late Future<List<Activity>> _future = _load();

  @override
  void initState() {
    super.initState();
    context
        .read<ApiClient>()
        .get('categories/')
        .then((res) {
          if (mounted) {
            setState(
              () => _categories = [
                for (final c in res as List)
                  Category.fromJson(c as Map<String, dynamic>),
              ],
            );
          }
        })
        .catchError((_) {});
  }

  Future<List<Activity>> _load() async {
    final res = await context.read<ApiClient>().get(
      'activities/',
      query: {
        'q': _search.text.trim(),
        'kategori': _category?.toString(),
        'kota': _city,
        'periode': _periode,
        'dari': _from == null ? null : _dateQuery(_from!),
        'sampai': _until == null ? null : _dateQuery(_until!),
      },
    ) as Map<String, dynamic>;
    _cities = [for (final c in res['cities'] as List) '$c'];
    return [
      for (final a in res['results'] as List)
        Activity.fromJson(a as Map<String, dynamic>),
    ];
  }

  Future<void> _toggleNearest() async {
    if (_here != null) {
      setState(() => _here = null);
      return;
    }
    setState(() => _locating = true);
    try {
      final here = await DeviceLocation.current();
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() => _here = here);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Jarak tiap kegiatan dari posisi perangkat, bila "Terdekat" aktif.
  Map<int, double> _distances(List<Activity> items) {
    final here = _here;
    if (here == null) return const {};
    return {
      for (final a in items)
        if (a.hasCoordinates) a.id: DeviceLocation.km(here, a.latitude!, a.longitude!),
    };
  }

  /// Urutkan dari yang terdekat; kegiatan tanpa koordinat di akhir.
  List<Activity> _sorted(List<Activity> items, Map<int, double> km) {
    if (km.isEmpty) return items;
    return [...items]..sort((a, b) => (km[a.id] ?? double.infinity).compareTo(km[b.id] ?? double.infinity));
  }

  void _refresh() => setState(() {
    _future = _load();
  });

  String _dateQuery(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: (start ? _from : _until) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
      helpText: start ? 'Pilih tanggal mulai' : 'Pilih tanggal akhir',
    );
    if (value == null || !mounted) return;
    setState(() {
      if (start) {
        _from = value;
        if (_until != null && _until!.isBefore(value)) _until = null;
      } else {
        _until = value;
      }
      _future = _load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _refresh(),
                  decoration: InputDecoration(
                    hintText: 'Cari kegiatan, lokasi, penyelenggara',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              _refresh();
                            },
                          ),
                  ),
                ),
              ),
              if (!widget.guest)
                IconButton(
                  tooltip: 'Arsip kegiatan',
                  icon: const Icon(Icons.bookmarks_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                  ),
                ),
              IconButton(
                tooltip: _map ? 'Tampilkan daftar' : 'Tampilkan peta',
                icon: Icon(_map ? Icons.view_list : Icons.map_outlined),
                onPressed: () => setState(() => _map = !_map),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: FilterChip(
                  avatar: _locating
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(_here == null ? Icons.near_me_outlined : Icons.near_me, size: 18),
                  showCheckmark: false,
                  label: Text(_locating ? 'Mencari lokasi' : 'Terdekat'),
                  selected: _here != null,
                  onSelected: _locating ? null : (_) => _toggleNearest(),
                ),
              ),
              for (final p in const {
                'upcoming': 'Akan datang',
                'past': 'Sebelumnya',
                'all': 'Semua',
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: ChoiceChip(
                    label: Text(p.value),
                    selected: _periode == p.key,
                    onSelected: (_) {
                      _periode = p.key;
                      _refresh();
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: PopupMenuButton<int?>(
                  onSelected: (v) {
                    _category = v;
                    _refresh();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: null,
                      child: Text('Semua kategori'),
                    ),
                    for (final c in _categories)
                      PopupMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(
                      _category == null
                          ? 'Kategori'
                          : _categories
                                    .where((c) => c.id == _category)
                                    .map((c) => c.name)
                                    .firstOrNull ??
                                'Kategori',
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: ActionChip(
                  avatar: const Icon(Icons.calendar_month_outlined, size: 18),
                  label: Text(
                    _from == null ? 'Dari tanggal' : _dateQuery(_from!),
                  ),
                  onPressed: () => _pickDate(start: true),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: ActionChip(
                  avatar: const Icon(Icons.event_outlined, size: 18),
                  label: Text(
                    _until == null ? 'Sampai tanggal' : _dateQuery(_until!),
                  ),
                  onPressed: () => _pickDate(start: false),
                ),
              ),
              if (_from != null || _until != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: ActionChip(
                    avatar: const Icon(Icons.clear, size: 18),
                    label: const Text('Hapus tanggal'),
                    onPressed: () => setState(() {
                      _from = null;
                      _until = null;
                      _future = _load();
                    }),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: PopupMenuButton<String?>(
                  onSelected: (v) {
                    _city = v;
                    _refresh();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: null, child: Text('Semua kota')),
                    for (final c in _cities)
                      PopupMenuItem(value: c, child: Text(c)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.place_outlined, size: 18),
                    label: Text(_city ?? 'Kota'),
                  ),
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
              if (snap.hasError)
                return ErrorState(message: '${snap.error}', onRetry: _refresh);
              final km = _distances(snap.data!);
              final items = _sorted(snap.data!, km);
              if (items.isEmpty) {
                return _EmptyExploreState(map: _map);
              }
              return _map
                  ? _MapView(items: items, guest: widget.guest, here: _here)
                  : _ListView(
                      items: items,
                      guest: widget.guest,
                      onChanged: _refresh,
                      distances: km,
                    );
            },
          ),
        ),
      ],
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({
    required this.items,
    required this.guest,
    required this.onChanged,
    this.distances = const {},
  });
  final List<Activity> items;
  final bool guest;
  final VoidCallback onChanged;
  final Map<int, double> distances;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => onChanged(),
    child: ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => ActivityCard(
        activity: items[i],
        guest: guest,
        onReturn: onChanged,
        distanceKm: distances[items[i].id],
      ),
    ),
  );
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.guest,
    this.onReturn,
    this.trailing,
    this.distanceKm,
  });
  final Activity activity;
  final bool guest;
  final VoidCallback? onReturn;
  final Widget? trailing;

  /// Jarak dari posisi perangkat, tampil saat filter "Terdekat" aktif.
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final a = activity;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActivityDetailScreen(id: a.id, guest: guest),
            ),
          );
          onReturn?.call();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      a.nama,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 4),
              Text(
                a.penyelenggara,
                style: const TextStyle(color: kInkSecondary),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.event_outlined, size: 16, color: kInkMuted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(formatDate(a.tanggalMulai))),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 16, color: kInkMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        a.namaLokasi,
                        a.kota,
                      ].where((e) => e.isNotEmpty).join(', '),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(a.kategori),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    a.sudahLewat ? 'Sudah berlalu' : 'Sisa ${a.sisaKuota} dari ${a.kuota} kuota',
                    style: const TextStyle(color: kInkMuted, fontSize: 13, fontFeatures: kTabular),
                  ),
                  if (distanceKm != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.near_me, size: 14, color: kGreen),
                        const SizedBox(width: 4),
                        Text(
                          '${distanceKm!.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            color: kGreen,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFeatures: kTabular,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({required this.items, required this.guest, this.here});
  final List<Activity> items;
  final bool guest;
  final Position? here;

  @override
  Widget build(BuildContext context) {
    final pins = items.where((a) => a.hasCoordinates).toList();
    if (pins.isEmpty) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Text(
              'Kegiatan ini belum memiliki koordinat untuk ditandai di peta. Detail lokasi tetap bisa dibuka dari daftar.',
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) => ActivityCard(
                activity: items[index],
                guest: guest,
              ),
            ),
          ),
        ],
      );
    }
    final me = here == null ? null : LatLng(here!.latitude, here!.longitude);
    final points = [for (final a in pins) LatLng(a.latitude!, a.longitude!), ?me];
    return FlutterMap(
      options: MapOptions(
        initialCameraFit: points.length == 1
            ? null
            : CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.all(48),
                maxZoom: 14,
              ),
        initialCenter: points.first,
        initialZoom: 12,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'id.ac.ui.volugreen_mobile',
        ),
        MarkerLayer(
          markers: [
            for (final a in pins)
              Marker(
                point: LatLng(a.latitude!, a.longitude!),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ActivityDetailScreen(id: a.id, guest: guest),
                    ),
                  ),
                  child: const Icon(Icons.location_on, color: kGreen, size: 40),
                ),
              ),
            if (me != null)
              Marker(
                point: me,
                width: 22,
                height: 22,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F7BEA),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x552F7BEA), blurRadius: 12, spreadRadius: 4)],
                  ),
                ),
              ),
          ],
        ),
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }
}


class _EmptyExploreState extends StatelessWidget {
  const _EmptyExploreState({required this.map});

  final bool map;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(map ? Icons.map_outlined : Icons.search_off, size: 44),
              const SizedBox(height: 12),
              Text(
                map
                    ? 'Belum ada kegiatan yang bisa ditampilkan di peta'
                    : 'Tidak ada kegiatan yang cocok dengan filter',
                textAlign: TextAlign.center,
              ),
              if (map) ...[
                const SizedBox(height: 8),
                Text(
                  'Coba ubah filter tanggal, kota, kategori, atau kata kunci',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).hintColor),
                ),
              ],
            ],
          ),
        ),
      );
}
